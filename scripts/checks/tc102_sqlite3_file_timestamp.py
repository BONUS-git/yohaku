#!/usr/bin/env python3
"""TC-102: 同梱の SQLite の iOS の申告の点検（G-072・ADR 0018・YOH-179）。

app/pubspec.yaml が sqlite3 に依存し、iOS が同梱のライブラリを使う（hooks の source の default か ios が sqlite3）
あいだは、app/ios/Runner/PrivacyInfo.xcprivacy に FileTimestamp（NSPrivacyAccessedAPICategoryFileTimestamp）と
理由 C617.1 があること。ほかの項（DiskSpace など）はあってよい。
標準ライブラリだけ・ネットワークなし。使い方: python3 -B scripts/checks/tc102_sqlite3_file_timestamp.py [--root DIR]
"""
import os
import plistlib
import re
import sys
import tempfile

PLIST = os.path.join("app", "ios", "Runner", "PrivacyInfo.xcprivacy")
PUBSPEC = os.path.join("app", "pubspec.yaml")
CAT = "NSPrivacyAccessedAPICategoryFileTimestamp"
REASON = "C617.1"


def uses_bundled_sqlite(text):
    if not re.search(r"^\s+sqlite3\s*:", text, re.M):
        return False
    # hooks.user_defines.sqlite3.source の中の default / ios を見る（なければ既定で同梱）
    src = re.search(r"^\s+source:\s*\n((?:\s{2,}\S.*\n?)*)", text, re.M)
    if not src:
        return True
    vals = dict(re.findall(r"^\s+(default|ios):\s*(\S+)", src.group(1), re.M))
    ios = vals.get("ios", vals.get("default", "sqlite3"))
    return ios == "sqlite3"


def check(root):
    pub = os.path.join(root, PUBSPEC)
    try:
        with open(pub, encoding="utf-8") as f:
            text = f.read()
    except OSError:
        return []
    if not uses_bundled_sqlite(text):
        return []
    try:
        with open(os.path.join(root, PLIST), "rb") as f:
            data = plistlib.load(f)
    except Exception as e:
        return ["PrivacyInfo.xcprivacy を読めない: %s" % type(e).__name__]
    apis = data.get("NSPrivacyAccessedAPITypes") if isinstance(data, dict) else None
    for a in apis if isinstance(apis, list) else []:
        if isinstance(a, dict) and a.get("NSPrivacyAccessedAPIType") == CAT:
            rs = a.get("NSPrivacyAccessedAPITypeReasons")
            if isinstance(rs, list) and REASON in rs:
                return []
    return ["同梱の SQLite を使うのに FileTimestamp の %s の申告がない" % REASON]


def plist_xml(apis):
    return ('<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict>'
            "<key>NSPrivacyAccessedAPITypes</key>%s</dict></plist>" % apis)


def api(typ, reason):
    return ("<dict><key>NSPrivacyAccessedAPIType</key><string>%s</string>"
            "<key>NSPrivacyAccessedAPITypeReasons</key><array>%s</array></dict>" % (typ, reason))


FT = api(CAT, "<string>C617.1</string>")
DS = api("NSPrivacyAccessedAPICategoryDiskSpace", "<string>E174.1</string>")
PUB_BUNDLED = "dependencies:\n  sqlite3: ^3.4.0\nhooks:\n  user_defines:\n    sqlite3:\n      source:\n        macos: system\n        default: sqlite3\n"
PUB_SYSTEM = "dependencies:\n  sqlite3: ^3.4.0\nhooks:\n  user_defines:\n    sqlite3:\n      source:\n        default: system\n"
PUB_IOS_SYSTEM = PUB_BUNDLED + "        ios: system\n"
PUB_NONE = "dependencies:\n  characters: ^1.4.0\n"

BAD = [
    ("項がない", PUB_BUNDLED, plist_xml("<array/>")),
    ("DiskSpace だけ", PUB_BUNDLED, plist_xml("<array>%s</array>" % DS)),
    ("理由が別の符号だけ", PUB_BUNDLED, plist_xml("<array>%s</array>" % api(CAT, "<string>3B52.1</string>"))),
    ("plist がない", PUB_BUNDLED, None),
]
GOOD = [
    ("項あり", PUB_BUNDLED, plist_xml("<array>%s</array>" % FT)),
    ("DiskSpace も並ぶ", PUB_BUNDLED, plist_xml("<array>%s%s</array>" % (DS, FT))),
    ("sqlite3 の依存なし", PUB_NONE, plist_xml("<array/>")),
    ("iOS が system", PUB_IOS_SYSTEM, plist_xml("<array/>")),
    ("default が system", PUB_SYSTEM, plist_xml("<array/>")),
]


def make(root, pub, plist):
    os.makedirs(os.path.join(root, "app", "ios", "Runner"), exist_ok=True)
    with open(os.path.join(root, PUBSPEC), "w", encoding="utf-8") as f:
        f.write(pub)
    if plist is not None:
        with open(os.path.join(root, PLIST), "w", encoding="utf-8") as f:
            f.write(plist)


def self_test():
    for label, pub, plist in BAD:
        with tempfile.TemporaryDirectory() as d:
            make(d, pub, plist)
            if not check(d):
                print("TC-102 自己テスト: 偽物が通った: %s" % label, file=sys.stderr)
                return False
    for label, pub, plist in GOOD:
        with tempfile.TemporaryDirectory() as d:
            make(d, pub, plist)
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
    print("TC-102 sqlite3: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
