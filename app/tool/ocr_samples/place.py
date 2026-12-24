"""マスターが秘書に渡す前に、描いた出力を手元で点検する（`--dest` の一時のディレクトリに写し、`--samples` のファイル（既定はレポジトリの samples.json）の font.sha256 を書き換える。点検には一時のコピーを指す）。標準ライブラリだけ。
`app/test_resources/ocr/` に置くのは秘書の `copy`（YOH-124）で、このスクリプトではない。

使い方:
  python3 app/tool/ocr_samples/place.py <出力のディレクトリ> --font-sha256 <hex> --dest D [--samples P]

断る条件（1 で終わり、何も書かない）: sha256 の形・余計なファイル・足りないファイル・シンボリックリンクや
通常でないもの・1 ファイル 5 MB 超 [assumed]・validate.py の点検の誤り。
表示するパスはレポジトリからの相対かファイル名だけ。
"""
import argparse
import json
import os
import re
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import validate  # noqa: E402

ROOT = validate.ROOT
MAX_BYTES = validate.MAX_BYTES
SHA_LINE_RE = re.compile(r'("sha256"\s*:\s*)(?:null|"[^"]*")')


def _rel(path):
    full = os.path.abspath(path)
    try:
        rel = os.path.relpath(full, ROOT)
    except ValueError:
        return os.path.basename(full)
    return os.path.basename(full) if rel.startswith("..") else rel


def inspect(src, doc, sha):
    """渡された出力の誤りの一覧を返す（空なら置いてよい）。"""
    errors = []
    if not SHA_RE_OK(sha):
        errors.append("sha256 の形（64 桁の16進数）")
    if not os.path.isdir(src):
        return errors + ["出力のディレクトリがない"]
    samples = doc.get("samples") if isinstance(doc, dict) else None
    if not isinstance(samples, list):
        return errors + ["samples.json の形が違う"]
    want = {s["id"] + ".png" for s in samples if isinstance(s, dict) and "id" in s}
    want |= {"lines.json", validate.NOTICE_NAME}
    have = set(os.listdir(src))
    for name in sorted(have - want):
        errors.append("余計なファイル: %s" % name)
    for name in sorted(want - have):
        errors.append("足りないファイル: %s" % name)
    for name in sorted(have & want):
        path = os.path.join(src, name)
        if os.path.islink(path) or not os.path.isfile(path):
            errors.append("通常のファイルでない: %s" % name)
        elif os.path.getsize(path) > MAX_BYTES:
            errors.append("5 MB を超える: %s" % name)
    if errors:
        return errors
    candidate = json.loads(json.dumps(doc))
    candidate["font"]["sha256"] = sha
    errors.extend(validate.validate(candidate, src, os.path.join(src, "lines.json")))
    errors.extend(validate.check_image_set(candidate, src))
    return errors


def SHA_RE_OK(sha):
    return isinstance(sha, str) and validate.SHA256_RE.fullmatch(sha) is not None


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("src")
    ap.add_argument("--font-sha256", required=True)
    ap.add_argument("--samples", default=validate.SAMPLES_PATH)
    ap.add_argument("--dest", required=True)
    args = ap.parse_args(argv)

    sha = args.font_sha256.strip().lower()
    with open(args.samples, encoding="utf-8") as fh:
        raw = fh.read()
    doc = json.loads(raw)
    errors = inspect(args.src, doc, sha)
    if not errors and len(SHA_LINE_RE.findall(raw)) != 1:
        errors.append("samples.json の font の sha256 の行が 1 か所でない")
    if not errors and os.path.exists(args.dest) and os.path.samefile(args.src, args.dest):
        errors.append("出力と置き場が同じディレクトリ（出力をレポジトリの外へ移してから渡す）")
    if errors:
        for e in errors:
            print("place: " + e, file=sys.stderr)
        return 1

    os.makedirs(args.dest, exist_ok=True)
    for name in sorted(os.listdir(args.src)):
        shutil.copyfile(os.path.join(args.src, name), os.path.join(args.dest, name))
    new = SHA_LINE_RE.sub(lambda m: m.group(1) + '"%s"' % sha, raw, count=1)
    with open(args.samples, "w", encoding="utf-8") as fh:
        fh.write(new)

    after = validate.validate(json.loads(new), args.dest, os.path.join(args.dest, "lines.json"))
    after += validate.check_image_set(json.loads(new), args.dest)
    for e in after:
        print("place: " + e, file=sys.stderr)
    if after:
        return 1
    print("place: ok（%s に %d ファイル、font.sha256 を固定）" % (_rel(args.dest), len(os.listdir(args.dest))))
    return 0


if __name__ == "__main__":
    sys.exit(main())
