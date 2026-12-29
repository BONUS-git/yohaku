#!/usr/bin/env python3
"""TC-042: Android のリリース版のマニフェストの点検（NFR-004・NFR-005・NFR-008・REQ-020・ADR 0008。YOH-080）。

- 権限が READ_CALENDAR だけ（INTERNET・ACCESS_NETWORK_STATE・CAMERA・READ_MEDIA_IMAGES・READ_EXTERNAL_STORAGE・
  WRITE_CALENDAR・POST_NOTIFICATIONS など、ほかのものがない）
- android:allowBackup="false"
- android:dataExtractionRules が指す xml があり、cloud-backup と device-transfer のどちらも、9 つの domain をすべて
  exclude し、include を持たない

[assumed] 「リリース版のマージ済みのマニフェスト」は、Gradle（ネットワークが要る）を動かさず、
app/android/app/src/main/AndroidManifest.xml に src/release/AndroidManifest.xml を重ねた近似で作る
（debug と profile は含めない。flutter create が INTERNET を置くのはそこだけ）。tools:node="remove" の権限は除く。
部品のマニフェストは重ならない。今の骨組みでも、Flutter の embedding が取り込む androidx（androidx.core 1.9 以上）の
マニフェストが、本物のリリース版のマージ済みのマニフェストに
`<applicationId>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` の uses-permission を足すとみられる（Gradle を動かして確かめてはいない）。
これは自分のアプリの署名の権限で、ほかのアプリがこのアプリの受信の部品へ送るのを防ぐ保護であり、外への通信をしない。
そのため許す一覧に、この名前（`.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` で終わるもの）だけを足す。
プラグインを足すチケットが、本物のマージ済みのマニフェストの点検に替えるか、その部品の権限をここへ足す。
標準ライブラリだけ・ネットワークなし。
使い方: python3 -B scripts/checks/tc042_android_manifest.py [--root DIR]
"""
import os
import sys
import tempfile
import xml.etree.ElementTree as ET

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import junit_write  # noqa: E402

A = "{http://schemas.android.com/apk/res/android}"
T = "{http://schemas.android.com/tools}"
SRC = os.path.join("app", "android", "app", "src")
ALLOWED = {"android.permission.READ_CALENDAR"}
# androidx.core が足す、自分のアプリの署名の権限（外への通信ではない）
SELF_SIGNED_SUFFIX = ".DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION"
DOMAINS = {"root", "file", "database", "sharedpref", "external",
           "device_root", "device_file", "device_database", "device_sharedpref"}


def load(path):
    return ET.parse(path).getroot()


def merged(root):
    """(権限の集合, application の属性の辞書, エラー) を返す"""
    main = os.path.join(root, SRC, "main", "AndroidManifest.xml")
    rel = os.path.join(root, SRC, "release", "AndroidManifest.xml")
    if not os.path.isfile(main):
        return None, None, ["main の AndroidManifest.xml がない"]
    perms = set()
    attrs = {}
    for p in (main, rel):
        if not os.path.isfile(p):
            continue
        try:
            m = load(p)
        except ET.ParseError:
            return None, None, ["%s が壊れた XML" % os.path.relpath(p, root)]
        for e in m:
            if e.tag in ("uses-permission", "uses-permission-sdk-23", "uses-permission-sdk-m"):
                name = e.get(A + "name")
                if e.get(T + "node") == "remove":
                    perms.discard(name)
                elif name:
                    perms.add(name)
            elif e.tag == "application":
                for k, v in e.attrib.items():
                    attrs[k] = v
    return perms, attrs, []


def check_rules(path):
    errors = []
    try:
        r = load(path)
    except (ET.ParseError, OSError):
        return ["dataExtractionRules の xml を読めない"]
    if r.tag != "data-extraction-rules":
        return ["dataExtractionRules の根が data-extraction-rules でない"]
    for section in ("cloud-backup", "device-transfer"):
        secs = r.findall(section)
        if len(secs) != 1:
            errors.append("%s が 1 つでない" % section)
            continue
        s = secs[0]
        if s.findall("include"):
            errors.append("%s に include がある" % section)
        if s.get("disableIfNoEncryptionCapabilities") is not None:
            errors.append("%s に disableIfNoEncryptionCapabilities がある（外すのは条件なしでなければならない）" % section)
        got = {e.get("domain") for e in s.findall("exclude") if e.get("path") in (".", "")}
        missing = DOMAINS - got
        if missing:
            errors.append("%s が外していない domain: %s" % (section, ", ".join(sorted(missing))))
    return errors


def check(root):
    perms, attrs, errors = merged(root)
    if errors:
        return errors
    extra = {p for p in perms - ALLOWED if not (p or "").endswith(SELF_SIGNED_SUFFIX)}
    if extra:
        errors.append("許さない権限がある: %s" % ", ".join(sorted(extra)))
    if ALLOWED - perms:
        errors.append("READ_CALENDAR がない")
    if attrs.get(A + "allowBackup") != "false":
        errors.append('android:allowBackup="false" でない')
    rules = attrs.get(A + "dataExtractionRules")
    if not rules or not rules.startswith("@xml/"):
        errors.append("android:dataExtractionRules がない")
    else:
        p = os.path.join(root, SRC, "main", "res", "xml", rules[len("@xml/"):] + ".xml")
        if not os.path.isfile(p):
            errors.append("dataExtractionRules の xml がない: %s" % rules)
        else:
            errors += check_rules(p)
    return errors


# ---- 自己テスト（崩した偽物では落ち、正しいものは通る） ----

def rules_xml(cloud=DOMAINS, device=DOMAINS, include=False, cond=False):
    def sec(name, doms, inc, c):
        attr = ' disableIfNoEncryptionCapabilities="true"' if c else ""
        return "<%s%s>%s%s</%s>" % (
            name, attr, "".join('<exclude domain="%s" path="."/>' % d for d in sorted(doms)),
            '<include domain="file" path="x"/>' if inc else "", name)
    parts = []
    if cloud is not None:
        parts.append(sec("cloud-backup", cloud, include, cond))
    if device is not None:
        parts.append(sec("device-transfer", device, False, False))
    return "<data-extraction-rules>%s</data-extraction-rules>" % "".join(parts)


def manifest(perms=("android.permission.READ_CALENDAR",), backup="false", rules="@xml/data_extraction_rules", removes=()):
    xs = ['<uses-permission android:name="%s"/>' % p for p in perms]
    xs += ['<uses-permission android:name="%s" tools:node="remove"/>' % p for p in removes]
    app = "<application %s %s/>" % ('android:allowBackup="%s"' % backup if backup is not None else "",
                                    'android:dataExtractionRules="%s"' % rules if rules is not None else "")
    return ('<manifest xmlns:android="http://schemas.android.com/apk/res/android" '
            'xmlns:tools="http://schemas.android.com/tools">%s%s</manifest>' % ("".join(xs), app))


def put(root, rel, text):
    p = os.path.join(root, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w", encoding="utf-8") as f:
        f.write(text)


def make(root, main=None, rules=None, release=None, debug=None):
    if main is not False:
        put(root, os.path.join(SRC, "main", "AndroidManifest.xml"), main if main is not None else manifest())
    if rules is not False:
        put(root, os.path.join(SRC, "main", "res", "xml", "data_extraction_rules.xml"), rules if rules is not None else rules_xml())
    if release is not None:
        put(root, os.path.join(SRC, "release", "AndroidManifest.xml"), release)
    if debug is not None:
        put(root, os.path.join(SRC, "debug", "AndroidManifest.xml"), debug)


def perm(n):
    return "android.permission." + n


BAD = [
    ("INTERNET", dict(main=manifest(perms=(perm("READ_CALENDAR"), perm("INTERNET"))))),
    ("ACCESS_NETWORK_STATE", dict(main=manifest(perms=(perm("READ_CALENDAR"), perm("ACCESS_NETWORK_STATE"))))),
    ("CAMERA", dict(main=manifest(perms=(perm("READ_CALENDAR"), perm("CAMERA"))))),
    ("READ_MEDIA_IMAGES", dict(main=manifest(perms=(perm("READ_CALENDAR"), perm("READ_MEDIA_IMAGES"))))),
    ("READ_EXTERNAL_STORAGE", dict(main=manifest(perms=(perm("READ_CALENDAR"), perm("READ_EXTERNAL_STORAGE"))))),
    ("WRITE_CALENDAR", dict(main=manifest(perms=(perm("READ_CALENDAR"), perm("WRITE_CALENDAR"))))),
    ("POST_NOTIFICATIONS", dict(main=manifest(perms=(perm("READ_CALENDAR"), perm("POST_NOTIFICATIONS"))))),
    ("署名の権限に似た名前の別の権限", dict(main=manifest(perms=(perm("READ_CALENDAR"), "com.example.yohaku.DYNAMIC_RECEIVER_NOT_EXPORTED")))),
    ("USE_BIOMETRIC",dict(main=manifest(perms=(perm("READ_CALENDAR"), perm("USE_BIOMETRIC"))))),
    ("release のマニフェストが INTERNET を足す", dict(release=manifest(perms=(perm("INTERNET"),), backup=None, rules=None))),
    ("READ_CALENDAR がない", dict(main=manifest(perms=()))),
    ("allowBackup が true", dict(main=manifest(backup="true"))),
    ("allowBackup がない", dict(main=manifest(backup=None))),
    ("release が allowBackup を true に戻す", dict(release=manifest(perms=(), backup="true", rules=None))),
    ("dataExtractionRules がない", dict(main=manifest(rules=None))),
    ("dataExtractionRules の xml がない", dict(rules=False)),
    ("cloud-backup がない", dict(rules=rules_xml(cloud=None))),
    ("device-transfer がない", dict(rules=rules_xml(device=None))),
    ("cloud-backup が domain を 1 つ外さない", dict(rules=rules_xml(cloud=DOMAINS - {"database"}))),
    ("device-transfer が domain を 1 つ外さない", dict(rules=rules_xml(device=DOMAINS - {"sharedpref"}))),
    ("include がある", dict(rules=rules_xml(include=True))),
    ("条件付きの除外", dict(rules=rules_xml(cond=True))),
    ("壊れた XML のマニフェスト", dict(main="<manifest>")),
    ("main のマニフェストがない", dict(main=False)),
]
GOOD = [
    ("基本", dict()),
    ("debug が INTERNET を足しても release には入らない", dict(debug=manifest(perms=(perm("INTERNET"),), backup=None, rules=None))),
    ("androidx が足す署名の権限は許す", dict(
        main=manifest(perms=(perm("READ_CALENDAR"), "com.example.yohaku.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION")))),
    ("release が tools:node=remove で外す", dict(
        main=manifest(perms=(perm("READ_CALENDAR"), perm("INTERNET"))),
        release=manifest(perms=(), backup=None, rules=None, removes=(perm("INTERNET"),)))),
]


def self_test():
    for label, kw in BAD:
        with tempfile.TemporaryDirectory() as d:
            make(d, **kw)
            if not check(d):
                print("TC-042 自己テスト: 偽物が通った: %s" % label, file=sys.stderr)
                return False
    for label, kw in GOOD:
        with tempfile.TemporaryDirectory() as d:
            make(d, **kw)
            errs = check(d)
            if errs:
                print("TC-042 自己テスト: 正しいものが落ちた: %s %s" % (label, errs), file=sys.stderr)
                return False
    return True


def main(argv):
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
    if "--root" in argv:
        root = argv[argv.index("--root") + 1]
    if not self_test():
        junit_write.write("tc042", "TC-042 Android のマニフェスト", ["自己テストが落ちた"])
        return 1
    errs = check(root)
    junit_write.write("tc042", "TC-042 Android のマニフェスト", errs)
    for e in errs:
        print("TC-042: " + e, file=sys.stderr)
    if errs:
        return 1
    print("TC-042: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
