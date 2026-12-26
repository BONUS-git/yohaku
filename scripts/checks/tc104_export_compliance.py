#!/usr/bin/env python3
"""TC-104: 暗号の輸出の申告の点検（G-048 (c)・security.md の「ストアの審査の申告」・YOH-105）。

- app/ios/Runner/Info.plist の ITSAppUsesNonExemptEncryption が bool の False であること
- app/pubspec.lock に暗号の部品がないこと
標準ライブラリだけ・ネットワークなし。test-results/ は読み書きしない。
使い方: python3 -B scripts/checks/tc104_export_compliance.py [--root DIR]
"""
import os
import plistlib
import re
import sys
import tempfile

KEY = "ITSAppUsesNonExemptEncryption"
PLIST = os.path.join("app", "ios", "Runner", "Info.plist")
LOCK = os.path.join("app", "pubspec.lock")
PUBSPEC = os.path.join("app", "pubspec.yaml")

# [assumed] 暗号の部品の名前。crypto はハッシュだけで暗号化をしないので入れない。
# archive は ZIP の暗号の部品を含みうる（ADR 0014）。
CRYPTO_EXACT = {
    "pointycastle", "encrypt", "cryptography", "cryptography_flutter",
    "webcrypto", "steel_crypt", "archive",
}
CRYPTO_SUBSTR = ("sqlcipher", "openssl", "sodium")


def is_crypto(name):
    n = name.lower()
    return n in CRYPTO_EXACT or any(s in n for s in CRYPTO_SUBSTR)


def lock_names(text):
    names = []
    for line in text.splitlines():
        # パッケージの見出し（2 字下げ）と git の依存の name: の行
        m = re.match(r"^  ([A-Za-z0-9_]+):\s*$", line)
        if m:
            names.append(m.group(1))
        m = re.match(r"^\s+name:\s*[\"']?([A-Za-z0-9_\-]+)[\"']?\s*$", line)
        if m:
            names.append(m.group(1))
    return names


def check(root):
    errors = []
    plist = os.path.join(root, PLIST)
    try:
        with open(plist, "rb") as f:
            data = plistlib.load(f)
        if not isinstance(data, dict) or data.get(KEY) is not False:
            errors.append("%s が false そのものでない" % KEY)
    except Exception as e:  # ファイルがない・壊れた XML
        errors.append("Info.plist を読めない: %s" % type(e).__name__)
    lock = os.path.join(root, LOCK)
    if os.path.exists(lock):
        try:
            with open(lock, encoding="utf-8") as f:
                text = f.read()
            for n in lock_names(text):
                if is_crypto(n):
                    errors.append("pubspec.lock に暗号の部品: %s" % n)
        except Exception as e:
            errors.append("pubspec.lock を読めない: %s" % type(e).__name__)
    elif os.path.exists(os.path.join(root, PUBSPEC)):
        errors.append("pubspec.yaml があるのに pubspec.lock がない")
    return errors


def make(root, plist_value="<false/>", lock=None, pubspec=False, plist_raw=None):
    if plist_raw is None:
        body = "" if plist_value is None else "<key>%s</key>%s" % (KEY, plist_value)
        plist_raw = ('<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict>%s</dict></plist>' % body)
    if plist_raw is not False:
        p = os.path.join(root, PLIST)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, "w", encoding="utf-8") as f:
            f.write(plist_raw)
    if lock is not None:
        os.makedirs(os.path.join(root, "app"), exist_ok=True)
        with open(os.path.join(root, LOCK), "w", encoding="utf-8") as f:
            f.write(lock)
    if pubspec:
        os.makedirs(os.path.join(root, "app"), exist_ok=True)
        with open(os.path.join(root, PUBSPEC), "w", encoding="utf-8") as f:
            f.write("name: x\n")


def lock_of(*names):
    return "packages:\n" + "".join(
        "  %s:\n    dependency: transitive\n    description:\n      name: %s\n      url: \"https://pub.dev\"\n    source: hosted\n" % (n, n)
        for n in names) + "sdks:\n  dart: \">=3.0.0\"\n"


GIT_LOCK = ("packages:\n  alias:\n    dependency: direct main\n    description:\n"
            "      name: pointycastle\n      url: \"https://example.invalid/x.git\"\n    source: git\n")

BAD = [
    ("true", dict(plist_value="<true/>")),
    ("キーがない", dict(plist_value=None)),
    ("文字列 NO", dict(plist_value="<string>NO</string>")),
    ("plist がない", dict(plist_raw=False)),
    ("壊れた XML", dict(plist_raw="<plist><dict>")),
    ("lock に pointycastle", dict(lock=lock_of("drift", "pointycastle"))),
    ("lock に sqlcipher", dict(lock=lock_of("sqlcipher_flutter_libs"))),
    ("lock に archive", dict(lock=lock_of("archive"))),
    ("git の依存の名前", dict(lock=GIT_LOCK)),
    ("lock がない", dict(pubspec=True)),
]
GOOD = [
    ("drift・crypto だけの lock", dict(lock=lock_of("drift", "crypto"), pubspec=True)),
    ("plist だけ", dict()),
]


def self_test():
    for label, kw in BAD:
        with tempfile.TemporaryDirectory() as d:
            make(d, **kw)
            if not check(d):
                print("TC-104 自己テスト: 偽物が通った: %s" % label, file=sys.stderr)
                return False
    for label, kw in GOOD:
        with tempfile.TemporaryDirectory() as d:
            make(d, **kw)
            errs = check(d)
            if errs:
                print("TC-104 自己テスト: 正しいものが落ちた: %s %s" % (label, errs), file=sys.stderr)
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
        print("TC-104: " + e, file=sys.stderr)
    if errs:
        return 1
    print("TC-104: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
