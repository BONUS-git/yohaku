#!/usr/bin/env python3
"""TC-129: OCR のモデルの SHA-256 の照らし合わせ（environment.md の守り・G-025 の (b)。部品の確かめ。YOH-080）。

app/assets/ocr/models.sha256 は `<64 桁の 16 進数>  <app/assets/ocr/ からの相対パス>` の行（sha256sum の形）。
`#` で始まる行と空行は読み飛ばす。`[assumed]` 行がなくてもよい（OCR のモデルとその行は YOH-034 が置く）。
- models.sha256 がない → 失敗
- 行の形・パス（絶対・`..`・重複）が正しくない、ファイルがない、SHA-256 が合わない → 失敗
- app/assets/ocr/ にある .onnx が一覧にない → 失敗
標準ライブラリだけ・ネットワークなし。prepare.sh も行があるときにこれを動かす。
使い方: python3 -B scripts/checks/tc129_ocr_models.py [--root DIR]
"""
import hashlib
import os
import re
import sys
import tempfile

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import junit_write  # noqa: E402

DIR = os.path.join("app", "assets", "ocr")
LIST = os.path.join(DIR, "models.sha256")
LINE = re.compile(r"^([0-9a-f]{64})  (\S.*)$")


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def check(root):
    errors = []
    lp = os.path.join(root, LIST)
    if not os.path.isfile(lp):
        return ["%s がない" % LIST.replace(os.sep, "/")]
    base = os.path.realpath(os.path.join(root, DIR))
    listed = set()
    with open(lp, encoding="utf-8") as f:
        lines = f.read().splitlines()
    for n, line in enumerate(lines, 1):
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        m = LINE.match(line)
        if not m:
            errors.append("%d 行目が「SHA-256（小文字 64 桁）+ 空白 2 つ + パス」の形でない" % n)
            continue
        want, rel = m.groups()
        parts = rel.replace("\\", "/").split("/")
        if rel.startswith("/") or ".." in parts or rel in listed:
            errors.append("%d 行目のパスが正しくない（絶対・..・重複）: %s" % (n, rel))
            continue
        listed.add(rel)
        p = os.path.realpath(os.path.join(base, rel))
        if not p.startswith(base + os.sep) or not os.path.isfile(p):
            errors.append("%d 行目のファイルがない: %s" % (n, rel))
        elif sha256(p) != want:
            errors.append("%d 行目の SHA-256 が合わない: %s" % (n, rel))
    for dp, _, fs in os.walk(base):
        for fn in fs:
            if fn.endswith(".onnx"):
                rel = os.path.relpath(os.path.join(dp, fn), base).replace(os.sep, "/")
                if rel not in listed:
                    errors.append("一覧にないモデルがある: %s" % rel)
    return errors


def put(root, rel, data):
    p = os.path.join(root, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "wb") as f:
        f.write(data)


def digest(b):
    return hashlib.sha256(b).hexdigest()


M = b"fake-model-bytes"


def make(root, lines=None, files=None, listfile=True):
    if listfile:
        put(root, LIST, ("# 偽の一覧\n" + (lines if lines is not None else "")).encode("utf-8"))
    for rel, data in (files or {}).items():
        put(root, os.path.join(DIR, rel), data)


BAD = [
    ("一覧のファイルがない", dict(listfile=False)),
    ("SHA-256 が合わない", dict(lines=digest(b"other") + "  det.onnx\n", files={"det.onnx": M})),
    ("1 バイト変えたモデル", dict(lines=digest(M) + "  det.onnx\n", files={"det.onnx": M + b"x"})),
    ("行のファイルがない", dict(lines=digest(M) + "  det.onnx\n")),
    ("一覧にないモデル", dict(files={"extra.onnx": M})),
    ("行の形が違う（空白 1 つ）", dict(lines=digest(M) + " det.onnx\n", files={"det.onnx": M})),
    ("大文字の SHA-256", dict(lines=digest(M).upper() + "  det.onnx\n", files={"det.onnx": M})),
    ("短い SHA-256", dict(lines="abc  det.onnx\n", files={"det.onnx": M})),
    ("パスが .. を含む", dict(lines=digest(M) + "  ../det.onnx\n", files={"det.onnx": M})),
    ("絶対パス", dict(lines=digest(M) + "  /etc/hosts\n")),
    ("パスが重なる", dict(lines=(digest(M) + "  det.onnx\n") * 2, files={"det.onnx": M})),
]
GOOD = [
    ("行がない", dict()),
    ("合うモデル 2 つ", dict(lines=digest(M) + "  det.onnx\n" + digest(b"b") + "  sub/rec.onnx\n",
                        files={"det.onnx": M, "sub/rec.onnx": b"b"})),
]


def self_test():
    for label, kw in BAD:
        with tempfile.TemporaryDirectory() as d:
            make(d, **kw)
            if not check(d):
                print("TC-129 自己テスト: 偽物が通った: %s" % label, file=sys.stderr)
                return False
    for label, kw in GOOD:
        with tempfile.TemporaryDirectory() as d:
            make(d, **kw)
            errs = check(d)
            if errs:
                print("TC-129 自己テスト: 正しいものが落ちた: %s %s" % (label, errs), file=sys.stderr)
                return False
    return True


def main(argv):
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
    if "--root" in argv:
        root = argv[argv.index("--root") + 1]
    if not self_test():
        junit_write.write("tc129", "TC-129 OCR モデルの SHA-256", ["自己テストが落ちた"])
        return 1
    errs = check(root)
    junit_write.write("tc129", "TC-129 OCR モデルの SHA-256", errs)
    for e in errs:
        print("TC-129: " + e, file=sys.stderr)
    if errs:
        return 1
    print("TC-129: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
