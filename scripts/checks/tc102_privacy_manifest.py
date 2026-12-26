#!/usr/bin/env python3
"""TC-102: iOS のプライバシーマニフェストの点検（G-048・security.md の「ストアの審査の申告」・YOH-104）。

- app/ios/Runner/PrivacyInfo.xcprivacy が追跡しない・追跡の宛先なし・集めるデータなし
- 理由が要る API は、種類と理由の符号（例 E174.1）の形が正しいこと（今は 0 件）
- 最上位のキーは 4 つだけ（書かれていない項目を足さない。[assumed]）
- project.pbxproj があれば Runner の資源に入っていること。pubspec.yaml があって pbxproj がなければ落とす。
  両方なければ plist だけを確かめる（[assumed]。pbxproj は G-066・YOH-165 で入る）
標準ライブラリだけ・ネットワークなし。test-results/ は読み書きしない。
使い方: python3 -B scripts/checks/tc102_privacy_manifest.py [--root DIR]
"""
import os
import plistlib
import re
import sys
import tempfile

PLIST = os.path.join("app", "ios", "Runner", "PrivacyInfo.xcprivacy")
PBXPROJ = os.path.join("app", "ios", "Runner.xcodeproj", "project.pbxproj")
PUBSPEC = os.path.join("app", "pubspec.yaml")
KEYS = {"NSPrivacyTracking", "NSPrivacyTrackingDomains",
        "NSPrivacyCollectedDataTypes", "NSPrivacyAccessedAPITypes"}
REASON = re.compile(r"^[0-9A-F]{4}\.[0-9]$")
RES = "/* PrivacyInfo.xcprivacy in Resources */"


def check_plist(path):
    errors = []
    try:
        with open(path, "rb") as f:
            data = plistlib.load(f)
    except Exception as e:  # ファイルがない・壊れた XML
        return ["PrivacyInfo.xcprivacy を読めない: %s" % type(e).__name__]
    if not isinstance(data, dict):
        return ["最上位が dict でない"]
    if set(data) != KEYS:
        errors.append("最上位のキーが決めた 4 つと違う: %s" % sorted(set(data) ^ KEYS))
    if data.get("NSPrivacyTracking") is not False:
        errors.append("NSPrivacyTracking が false そのものでない")
    for k in ("NSPrivacyTrackingDomains", "NSPrivacyCollectedDataTypes"):
        if data.get(k) != [] or not isinstance(data.get(k), list):
            errors.append("%s が空の一覧でない" % k)
    apis = data.get("NSPrivacyAccessedAPITypes")
    if not isinstance(apis, list):
        errors.append("NSPrivacyAccessedAPITypes が一覧でない")
    else:
        for a in apis:
            t = a.get("NSPrivacyAccessedAPIType") if isinstance(a, dict) else None
            rs = a.get("NSPrivacyAccessedAPITypeReasons") if isinstance(a, dict) else None
            if not (isinstance(t, str) and t.startswith("NSPrivacyAccessedAPICategory")):
                errors.append("API の種類が正しくない: %r" % (t,))
            if not (isinstance(rs, list) and rs and all(isinstance(r, str) and REASON.match(r) for r in rs)):
                errors.append("API の理由の符号が正しくない: %r" % (rs,))
    return errors


def check_pbxproj(text):
    # Runner のターゲットの buildPhases の ID を取り、その資源の段に入っているかを見る
    m = re.search(r"/\* Begin PBXNativeTarget section \*/(.*?)/\* End PBXNativeTarget section \*/", text, re.S)
    if not m:
        return ["pbxproj に PBXNativeTarget がない"]
    phases = None
    # ターゲットを 1 つずつ（ID /* 名 */ = { ... }; ）に分け、name = Runner; を持つ 1 つの中だけを読む
    for t in re.finditer(r"\n\t\t[0-9A-Za-z]+ /\*[^*]*\*/ = \{\n(.*?)\n\t\t\};", m.group(1), re.S):
        body = t.group(1)
        if not re.search(r"^\t\t\tname = Runner;", body, re.M):
            continue
        bp = re.search(r"buildPhases = \((.*?)\);", body, re.S)
        if bp:
            phases = re.findall(r"([0-9A-Fa-f]{8,})", bp.group(1))
    if phases is None:
        return ["pbxproj に Runner のターゲットがない"]
    res = re.search(r"/\* Begin PBXResourcesBuildPhase section \*/(.*?)/\* End PBXResourcesBuildPhase section \*/", text, re.S)
    ok = False
    if res:
        for b in re.finditer(r"([0-9A-Fa-f]{8,}) /\*[^*]*\*/ = \{\s*isa = PBXResourcesBuildPhase;(.*?)\n\t\t\};", res.group(1), re.S):
            if b.group(1) in phases and RES in b.group(2):
                ok = True
    errors = [] if ok else ["Runner の資源に PrivacyInfo.xcprivacy が入っていない"]
    if not re.search(r"path = PrivacyInfo\.xcprivacy", text):
        errors.append("pbxproj に PrivacyInfo.xcprivacy のファイル参照がない")
    return errors


def check(root):
    errors = check_plist(os.path.join(root, PLIST))
    pbx = os.path.join(root, PBXPROJ)
    if os.path.exists(pbx):
        try:
            with open(pbx, encoding="utf-8") as f:
                errors += check_pbxproj(f.read())
        except Exception as e:
            errors.append("project.pbxproj を読めない: %s" % type(e).__name__)
    elif os.path.exists(os.path.join(root, PUBSPEC)):
        errors.append("pubspec.yaml があるのに project.pbxproj がない")
    return errors


def plist_xml(body):
    return ('<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict>%s</dict></plist>' % body)


def good_body(tracking="<false/>", domains="<array/>", collected="<array/>", apis="<array/>", extra=""):
    parts = []
    if tracking is not None:
        parts.append("<key>NSPrivacyTracking</key>" + tracking)
    parts.append("<key>NSPrivacyTrackingDomains</key>" + domains)
    parts.append("<key>NSPrivacyCollectedDataTypes</key>" + collected)
    parts.append("<key>NSPrivacyAccessedAPITypes</key>" + apis)
    return "".join(parts) + extra


def api(typ="NSPrivacyAccessedAPICategoryDiskSpace", reasons="<string>E174.1</string>", with_reasons=True):
    r = "<key>NSPrivacyAccessedAPITypeReasons</key><array>%s</array>" % reasons if with_reasons else ""
    return "<array><dict><key>NSPrivacyAccessedAPIType</key><string>%s</string>%s</dict></array>" % (typ, r)


def pbx(runner_res=True, tests_res=False, ref=True, tests_first=False):
    r_item = "\t\t\t\tAAAAAAAA1 %s,\n" % RES if runner_res else ""
    t_item = "\t\t\t\tBBBBBBBB1 %s,\n" % RES if tests_res else ""
    runner = ("\t\tT1111111 /* Runner */ = {\n\t\t\tisa = PBXNativeTarget;\n"
              "\t\t\tbuildPhases = (\n\t\t\t\tA1111111 /* Resources */,\n\t\t\t);\n\t\t\tname = Runner;\n\t\t};\n")
    tests = ("\t\tT2222222 /* RunnerTests */ = {\n\t\t\tisa = PBXNativeTarget;\n"
             "\t\t\tbuildPhases = (\n\t\t\t\tA2222222 /* Resources */,\n\t\t\t);\n\t\t\tname = RunnerTests;\n\t\t};\n")
    targets = (tests + runner) if tests_first else (runner + tests)
    return (
        "/* Begin PBXNativeTarget section */\n" + targets +
        "/* End PBXNativeTarget section */\n"
        "/* Begin PBXResourcesBuildPhase section */\n"
        "\t\tA1111111 /* Resources */ = {\n\t\t\tisa = PBXResourcesBuildPhase;\n\t\t\tfiles = (\n%s\t\t\t);\n\t\t};\n"
        "\t\tA2222222 /* Resources */ = {\n\t\t\tisa = PBXResourcesBuildPhase;\n\t\t\tfiles = (\n%s\t\t\t);\n\t\t};\n"
        "/* End PBXResourcesBuildPhase section */\n"
        "%s" % (r_item.replace("AAAAAAAA1", "AAAAAAAA"), t_item.replace("BBBBBBBB1", "BBBBBBBB"),
                "/* Begin PBXFileReference section */\n\t\tFFFFFFFF /* PrivacyInfo.xcprivacy */ = {isa = PBXFileReference; path = PrivacyInfo.xcprivacy; };\n/* End PBXFileReference section */\n" if ref else ""))


def make(root, raw=None, pbxproj=None, pubspec=False):
    if raw is None:
        raw = plist_xml(good_body())
    if raw is not False:
        p = os.path.join(root, PLIST)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, "w", encoding="utf-8") as f:
            f.write(raw)
    if pbxproj is not None:
        p = os.path.join(root, PBXPROJ)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, "w", encoding="utf-8") as f:
            f.write(pbxproj)
    if pubspec:
        os.makedirs(os.path.join(root, "app"), exist_ok=True)
        with open(os.path.join(root, PUBSPEC), "w", encoding="utf-8") as f:
            f.write("name: x\n")


BAD = [
    ("Tracking が true", dict(raw=plist_xml(good_body(tracking="<true/>")))),
    ("Tracking がない", dict(raw=plist_xml(good_body(tracking=None)))),
    ("Tracking が文字列", dict(raw=plist_xml(good_body(tracking="<string>NO</string>")))),
    ("集めるデータが 1 件", dict(raw=plist_xml(good_body(collected="<array><dict><key>x</key><string>y</string></dict></array>")))),
    ("追跡の宛先が 1 件", dict(raw=plist_xml(good_body(domains="<array><string>example.invalid</string></array>")))),
    ("API の項に理由がない", dict(raw=plist_xml(good_body(apis=api(with_reasons=False))))),
    ("理由が空の一覧", dict(raw=plist_xml(good_body(apis=api(reasons=""))))),
    ("理由の符号の形が違う", dict(raw=plist_xml(good_body(apis=api(reasons="<string>e174.1</string>"))))),
    ("余分な最上位のキー", dict(raw=plist_xml(good_body(extra="<key>Extra</key><true/>")))),
    ("ファイルがない", dict(raw=False)),
    ("壊れた XML", dict(raw="<plist><dict>")),
    ("pbxproj に参照がない", dict(pbxproj=pbx(runner_res=False, ref=False))),
    ("RunnerTests の資源にだけある", dict(pbxproj=pbx(runner_res=False, tests_res=True))),
    ("pubspec があって pbxproj がない", dict(pubspec=True)),
    ("RunnerTests が先に並び、その資源にだけある", dict(pbxproj=pbx(runner_res=False, tests_res=True, tests_first=True))),
]
GOOD = [
    ("plist だけ", dict()),
    ("DiskSpace + E174.1", dict(raw=plist_xml(good_body(apis=api())))),
    ("Runner の資源に入った pbxproj", dict(pbxproj=pbx(), pubspec=True)),
    ("RunnerTests が先に並び、Runner の資源にある", dict(pbxproj=pbx(tests_first=True), pubspec=True)),
]


def self_test():
    for label, kw in BAD:
        with tempfile.TemporaryDirectory() as d:
            make(d, **kw)
            if not check(d):
                print("TC-102 自己テスト: 偽物が通った: %s" % label, file=sys.stderr)
                return False
    for label, kw in GOOD:
        with tempfile.TemporaryDirectory() as d:
            make(d, **kw)
            errs = check(d)
            if errs:
                print("TC-102 自己テスト: 正しいものが落ちた: %s %s" % (label, errs), file=sys.stderr)
                return False
    return True


def main(argv):
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
    if "--root" in argv:
        root = argv[argv.index("--root") + 1]
    if not self_test():
        return 1
    errs = check(root)
    for e in errs:
        print("TC-102: " + e, file=sys.stderr)
    if errs:
        return 1
    print("TC-102: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
