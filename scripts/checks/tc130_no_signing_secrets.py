#!/usr/bin/env python3
"""TC-130: 署名の鍵と key.properties がレポジトリにない点検（environment.md の守り・G-025 の (c)。部品の確かめ。YOH-080）。

- 作業場所に、署名の鍵・証明書・key.properties のファイルがない
  （key.properties・*.jks・*.keystore・*.p12・*.pfx・*.p8・*.mobileprovision・*.provisionprofile・*.pem・*.key）
- テキストのファイルに、秘密鍵の PEM の見出しや、署名の storePassword / keyPassword の値の行がない
- .gitignore に key.properties・*.jks・*.keystore の行がある
置き場の外の依存・道具（.git・.flutter-sdk・.pub-cache・.flutter-home・.venv・node_modules・build・.dart_tool）は見ない。
標準ライブラリだけ・ネットワークなし。
使い方: python3 -B scripts/checks/tc130_no_signing_secrets.py [--root DIR]
"""
import os
import re
import sys
import tempfile

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import junit_write  # noqa: E402

SKIP_DIRS = {".git", ".flutter-sdk", ".pub-cache", ".flutter-home", ".venv", "node_modules", "build",
             ".dart_tool", "__pycache__", ".fonts", "test-results"}
NAMES = {"key.properties"}
EXTS = (".jks", ".keystore", ".p12", ".pfx", ".p8", ".mobileprovision", ".provisionprofile", ".pem", ".key")
PEM = re.compile("-" * 5 + "BEGIN (?:[A-Z0-9]+ )*PRIVATE KEY" + "-" * 5)
# 値そのもの（引用した文字列、または .properties の形の語）だけ。変数や関数から読む書き方は値でない
PASS = re.compile(r"^[ \t]*(?:storePassword|keyPassword)[ \t]*[=:][ \t]*(?:\"[^\"$]+\"|'[^'$]+'|[A-Za-z0-9_./+-]+[ \t]*$)", re.M)
IGNORE_WANT = ("key.properties", "*.jks", "*.keystore")
MAX = 1 << 20


def check(root):
    errors = []
    for dp, dns, fns in os.walk(root):
        dns[:] = [d for d in dns if d not in SKIP_DIRS]
        for fn in fns:
            p = os.path.join(dp, fn)
            rel = os.path.relpath(p, root)
            if fn in NAMES or fn.lower().endswith(EXTS):
                errors.append("署名の鍵や key.properties のファイルがある: %s" % rel)
                continue
            try:
                if os.path.islink(p) or os.path.getsize(p) > MAX:
                    continue
                with open(p, "rb") as f:
                    data = f.read()
            except OSError:
                continue
            if b"\0" in data:
                continue
            text = data.decode("utf-8", errors="replace")
            if PEM.search(text):
                errors.append("秘密鍵の PEM がある: %s" % rel)
            if PASS.search(text):
                errors.append("署名のパスワードの値がある: %s" % rel)
    gi = os.path.join(root, ".gitignore")
    try:
        with open(gi, encoding="utf-8") as f:
            lines = {ln.strip() for ln in f}
    except OSError:
        lines = set()
    for w in IGNORE_WANT:
        if w not in lines:
            errors.append(".gitignore に %s の行がない" % w)
    return errors


def put(root, rel, text):
    p = os.path.join(root, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w", encoding="utf-8") as f:
        f.write(text)


def make(root, files=None, ignore="key.properties\n*.jks\n*.keystore\n"):
    if ignore is not None:
        put(root, ".gitignore", ignore)
    put(root, "README.md", "# 偽\n")
    for rel, text in (files or {}).items():
        put(root, rel, text)


BEGIN = "-----BEGIN " + "RSA PRIVATE KEY-----\nxx\n"
BAD = [
    ("key.properties", dict(files={"app/android/key.properties": "x=1\n"})),
    (".jks", dict(files={"app/android/upload.jks": "x"})),
    (".keystore", dict(files={"a/release.keystore": "x"})),
    (".p12", dict(files={"ios/cert.P12": "x"})),
    (".mobileprovision", dict(files={"ios/a.mobileprovision": "x"})),
    ("秘密鍵の PEM（ファイル名は普通）", dict(files={"notes.txt": BEGIN})),
    ("storePassword の値", dict(files={"app/android/app/build.gradle.kts": "storePassword = abc123\n"})),
    ("keyPassword の値", dict(files={"a.properties": "keyPassword=abc\n"})),
    (".gitignore に key.properties がない", dict(ignore="*.jks\n*.keystore\n")),
    (".gitignore がない", dict(ignore=None)),
]
GOOD = [
    ("基本", dict()),
    ("パスワードを読むだけのコード", dict(files={"app/android/app/build.gradle.kts": 'storePassword = keyProps["storePassword"]\n'})),
    ("道具の置き場の鍵は見ない", dict(files={".flutter-sdk/x/a.pem": "x", ".pub-cache/k.key": "x"})),
]


def self_test():
    for label, kw in BAD:
        with tempfile.TemporaryDirectory() as d:
            make(d, **kw)
            if not check(d):
                print("TC-130 自己テスト: 偽物が通った: %s" % label, file=sys.stderr)
                return False
    for label, kw in GOOD:
        with tempfile.TemporaryDirectory() as d:
            make(d, **kw)
            errs = check(d)
            if errs:
                print("TC-130 自己テスト: 正しいものが落ちた: %s %s" % (label, errs), file=sys.stderr)
                return False
    return True


def main(argv):
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
    if "--root" in argv:
        root = argv[argv.index("--root") + 1]
    if not self_test():
        junit_write.write("tc130", "TC-130 署名の鍵がない", ["自己テストが落ちた"])
        return 1
    errs = check(root)
    junit_write.write("tc130", "TC-130 署名の鍵がない", errs)
    for e in errs:
        print("TC-130: " + e, file=sys.stderr)
    if errs:
        return 1
    print("TC-130: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
