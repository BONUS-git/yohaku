#!/usr/bin/env python3
"""TC-043: iOS の Info.plist・entitlements と、バックアップから外す印の点検（NFR-004・NFR-005・NFR-008・ADR 0007・ADR 0008。YOH-080）。

- Info.plist に NSAppTransportSecurity がない
- 使う理由の文（NS...UsageDescription）が NSCameraUsageDescription と NSCalendarsFullAccessUsageDescription の 2 つだけで、空でない
- Runner.entitlements があり、通信・iCloud・プッシュなどの項目がない [assumed: 禁じる接頭辞は下の FORBIDDEN]
- project.pbxproj があれば CODE_SIGN_ENTITLEMENTS が Runner/Runner.entitlements を指す
- AppDelegate.swift が MethodChannel と isExcludedFromBackup = true（NSURLIsExcludedFromBackupKey）を持ち、
  lib/app_data_directory.dart が同じチャンネルの名前とメソッドの名前で呼ぶ（単体テストは app/test/app_data_directory_test.dart）
標準ライブラリだけ・ネットワークなし。
使い方: python3 -B scripts/checks/tc043_ios_plist.py [--root DIR]
"""
import os
import plistlib
import re
import sys
import tempfile

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import junit_write  # noqa: E402

IOS = os.path.join("app", "ios")
INFO = os.path.join(IOS, "Runner", "Info.plist")
ENT = os.path.join(IOS, "Runner", "Runner.entitlements")
PBX = os.path.join(IOS, "Runner.xcodeproj", "project.pbxproj")
SWIFT = os.path.join(IOS, "Runner", "AppDelegate.swift")
DART = os.path.join("app", "lib", "app_data_directory.dart")
USAGE_OK = {"NSCameraUsageDescription", "NSCalendarsFullAccessUsageDescription"}
USAGE = re.compile(r"^NS.*UsageDescription$")
FORBIDDEN = ("com.apple.security.network", "com.apple.developer.networking",
             "com.apple.developer.associated-domains", "com.apple.developer.icloud",
             "com.apple.developer.ubiquity", "aps-environment")
CHANNEL = "yohaku/app_data"
METHOD = "excludeFromBackup"


def load_plist(path):
    with open(path, "rb") as f:
        d = plistlib.load(f)
    if not isinstance(d, dict):
        raise ValueError("dict でない")
    return d


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def scene_errors(info):
    """UIScene の構成があり SceneDelegate を指すこと（AppDelegate が FlutterImplicitEngineDelegate を使うため。なければ
    didInitializeImplicitFlutterEngine が呼ばれず、yohaku/app_data が登録されない）。"""
    try:
        confs = info["UIApplicationSceneManifest"]["UISceneConfigurations"]["UIWindowSceneSessionRoleApplication"]
        if any(isinstance(c, dict) and str(c.get("UISceneDelegateClassName", "")).endswith("SceneDelegate") for c in confs):
            return []
    except (KeyError, TypeError):
        pass
    return ["Info.plist に SceneDelegate を指す UIApplicationSceneManifest がない"]


def check(root):
    errors = []
    try:
        info = load_plist(os.path.join(root, INFO))
    except Exception as e:
        info = None
        errors.append("Info.plist を読めない: %s" % type(e).__name__)
    if info is not None:
        if "NSAppTransportSecurity" in info:
            errors.append("Info.plist に NSAppTransportSecurity がある")
        keys = {k for k in info if USAGE.match(k)}
        if keys != USAGE_OK:
            errors.append("使う理由の文が 2 つだけでない: 足りない=%s 余計=%s" % (sorted(USAGE_OK - keys), sorted(keys - USAGE_OK)))
        for k in USAGE_OK & keys:
            if not (isinstance(info[k], str) and info[k].strip()):
                errors.append("%s の文が空" % k)
        errors.extend(scene_errors(info))
    try:
        ent = load_plist(os.path.join(root, ENT))
        for k in ent:
            if k.startswith(FORBIDDEN):
                errors.append("entitlements に通信などの項目がある: %s" % k)
    except Exception as e:
        errors.append("Runner.entitlements を読めない: %s" % type(e).__name__)
    pbx = os.path.join(root, PBX)
    if os.path.exists(pbx):
        text = read(pbx)
        refs = re.findall(r"CODE_SIGN_ENTITLEMENTS = ([^;]+);", text)
        if not refs or any(r.strip() != "Runner/Runner.entitlements" for r in refs):
            errors.append("pbxproj の CODE_SIGN_ENTITLEMENTS が Runner/Runner.entitlements でない")
    try:
        swift = read(os.path.join(root, SWIFT))
        if not re.search(r"FlutterMethodChannel\(\s*name:\s*\"%s\"" % re.escape(CHANNEL), swift):
            errors.append("AppDelegate.swift にチャンネル %s がない" % CHANNEL)
        if '"%s"' % METHOD not in swift:
            errors.append("AppDelegate.swift にメソッド %s がない" % METHOD)
        if not re.search(r"isExcludedFromBackup\s*=\s*true", swift):
            errors.append("AppDelegate.swift が isExcludedFromBackup = true を付けない")
    except OSError:
        errors.append("AppDelegate.swift を読めない")
    try:
        dart = read(os.path.join(root, DART))
        if "'%s'" % CHANNEL not in dart or "'%s'" % METHOD not in dart or "invokeMethod" not in dart:
            errors.append("app_data_directory.dart がチャンネルとメソッドを呼ばない")
    except OSError:
        errors.append("app_data_directory.dart を読めない")
    return errors


# ---- 自己テスト ----

def plist_text(d):
    return plistlib.dumps(d).decode("utf-8")


SCENE = {"UISceneConfigurations": {"UIWindowSceneSessionRoleApplication": [
    {"UISceneDelegateClassName": "$(PRODUCT_MODULE_NAME).SceneDelegate", "UISceneConfigurationName": "flutter"}]}}
GOOD_INFO = {"CFBundleName": "x", "NSCameraUsageDescription": "撮影", "NSCalendarsFullAccessUsageDescription": "予定",
             "UIApplicationSceneManifest": SCENE}
GOOD_SWIFT = ('FlutterMethodChannel(name: "yohaku/app_data", binaryMessenger: m)\n'
              'call.method == "excludeFromBackup"\nvalues.isExcludedFromBackup = true\n')
GOOD_DART = "const MethodChannel('yohaku/app_data'); invokeMethod('excludeFromBackup', p);"
GOOD_PBX = "CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;\n"


def put(root, rel, text):
    p = os.path.join(root, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w", encoding="utf-8") as f:
        f.write(text)


def make(root, info=None, ent=None, pbx=GOOD_PBX, swift=GOOD_SWIFT, dart=GOOD_DART):
    for rel, v, default in ((INFO, info, plist_text(GOOD_INFO)), (ENT, ent, plist_text({})),
                            (PBX, pbx, None), (SWIFT, swift, None), (DART, dart, None)):
        if v is False:
            continue
        if v is None:
            v = default
        if v is not None:
            put(root, rel, v)


def with_info(**extra):
    d = dict(GOOD_INFO)
    d.update(extra)
    return plist_text(d)


BAD = [
    ("NSAppTransportSecurity がある", dict(info=with_info(NSAppTransportSecurity={"NSAllowsArbitraryLoads": True}))),
    ("NSFaceIDUsageDescription がある", dict(info=with_info(NSFaceIDUsageDescription="x"))),
    ("NSPhotoLibraryUsageDescription がある", dict(info=with_info(NSPhotoLibraryUsageDescription="x"))),
    ("NSCalendarsUsageDescription（古い名前）がある", dict(info=with_info(NSCalendarsUsageDescription="x"))),
    ("カメラの文がない", dict(info=plist_text({"NSCalendarsFullAccessUsageDescription": "予定", "UIApplicationSceneManifest": SCENE}))),
    ("カレンダーの文がない", dict(info=plist_text({"NSCameraUsageDescription": "撮影", "UIApplicationSceneManifest": SCENE}))),
    ("scene の構成がない", dict(info=plist_text({"NSCameraUsageDescription": "撮影", "NSCalendarsFullAccessUsageDescription": "予定"}))),
    ("scene が SceneDelegate を指さない", dict(info=with_info(UIApplicationSceneManifest={
        "UISceneConfigurations": {"UIWindowSceneSessionRoleApplication": [{"UISceneConfigurationName": "flutter"}]}}))),
    ("カメラの文が空", dict(info=with_info(NSCameraUsageDescription="  "))),
    ("Info.plist がない", dict(info=False)),
    ("壊れた Info.plist", dict(info="<plist><dict>")),
    ("entitlements がネットワークのクライアントを持つ", dict(ent=plist_text({"com.apple.security.network.client": True}))),
    ("entitlements が iCloud を持つ", dict(ent=plist_text({"com.apple.developer.icloud-services": ["CloudKit"]}))),
    ("entitlements がプッシュを持つ", dict(ent=plist_text({"aps-environment": "production"}))),
    ("entitlements がない", dict(ent=False)),
    ("pbxproj が entitlements を指さない", dict(pbx="IPHONEOS_DEPLOYMENT_TARGET = 17.0;\n")),
    ("pbxproj が別の entitlements を指す", dict(pbx="CODE_SIGN_ENTITLEMENTS = Other/X.entitlements;\n")),
    ("Swift が印を付けない", dict(swift=GOOD_SWIFT.replace("= true", "= false"))),
    ("Swift のチャンネルの名前が違う", dict(swift=GOOD_SWIFT.replace("yohaku/app_data", "other"))),
    ("Swift がない", dict(swift=False)),
    ("Dart が呼ばない", dict(dart="const MethodChannel('yohaku/app_data');")),
    ("Dart のメソッドの名前が違う", dict(dart=GOOD_DART.replace("excludeFromBackup", "other"))),
    ("Dart がない", dict(dart=False)),
]
GOOD = [
    ("基本", dict()),
    ("pbxproj なし", dict(pbx=False)),
    ("NSAppleMusicUsageDescription 以外の NS キー", dict(info=with_info(NSHumanReadableCopyright="x"))),
]


def self_test():
    for label, kw in BAD:
        with tempfile.TemporaryDirectory() as d:
            make(d, **kw)
            if not check(d):
                print("TC-043 自己テスト: 偽物が通った: %s" % label, file=sys.stderr)
                return False
    for label, kw in GOOD:
        with tempfile.TemporaryDirectory() as d:
            make(d, **kw)
            errs = check(d)
            if errs:
                print("TC-043 自己テスト: 正しいものが落ちた: %s %s" % (label, errs), file=sys.stderr)
                return False
    return True


def main(argv):
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
    if "--root" in argv:
        root = argv[argv.index("--root") + 1]
    if not self_test():
        junit_write.write("tc043", "TC-043 iOS の Info.plist", ["自己テストが落ちた"])
        return 1
    errs = check(root)
    junit_write.write("tc043", "TC-043 iOS の Info.plist", errs)
    for e in errs:
        print("TC-043: " + e, file=sys.stderr)
    if errs:
        return 1
    print("TC-043: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
