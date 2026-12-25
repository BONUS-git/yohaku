"""レポジトリの外のサンプルでの OCR の計測（FR-043・TC-114）。標準ライブラリだけ。

使い方:
  python3 app/tool/ocr_samples/external.py <外のディレクトリ> <結果の JSONL> \\
      --date D --os OS --device 機種 --model モデル --commit C

外のディレクトリには、`samples.json`（`{"samples": [{id, condition, total, date, store, ...}]}`）と、
id ごとの画像 `<id>.png|jpg|jpeg|heic` を 1 つずつ置く。画像の中身は開かない（あるかどうかだけ見る）。
結果の JSONL は `metrics.py` と同じ形。OCR は動かさず、集計だけをする。

守り（`.ai/security.md`・`.ai/api.md` の「外のサンプルの道具」）:
- 何かを開く前に、ディレクトリ・`samples.json`・結果のファイルを `realpath` で解き、レポジトリの中なら何も読まずに 1 で終わる
- 一覧の形が違う・画像がない（または 2 つある・レポジトリの中を指す）・id が重なるときも 1 で終わる
- 結果は標準出力にだけ出す。ファイルを書かず、通信しない
"""
import argparse
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import metrics  # noqa: E402

ROOT = os.path.realpath(os.path.join(HERE, "..", "..", ".."))
LIST_NAME = "samples.json"  # [assumed] 外の一覧の名前
KEYS = ("id", "condition", "total", "date", "store")
IMAGE_EXTS = ("png", "jpg", "jpeg", "heic")
_ID = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_-]*$")


def _inside_repo(path):
    real = os.path.realpath(path)
    try:
        return os.path.commonpath([real, ROOT]) == ROOT
    except ValueError:
        return False


def check_list(doc):
    """一覧の形の誤りの文の一覧（なければ空）。"""
    if not isinstance(doc, dict) or not isinstance(doc.get("samples"), list):
        return ["一覧が {\"samples\": [...]} の形でない"]
    samples = doc["samples"]
    if not samples:
        return ["一覧が空"]
    errors = []
    seen = set()
    for i, s in enumerate(samples):
        if not isinstance(s, dict):
            errors.append("%d 番目がオブジェクトでない" % i)
            continue
        missing = [k for k in KEYS if k not in s]
        if missing:
            errors.append("%d 番目に鍵がない: %s" % (i, ", ".join(missing)))
            continue
        sid = s["id"]
        if not isinstance(sid, str) or not _ID.match(sid):
            errors.append("%d 番目の id が使えない形" % i)
            continue
        if sid in seen:
            errors.append("id が重なっている: " + sid)
        seen.add(sid)
        total = s["total"]
        if total is not None and (isinstance(total, bool) or not isinstance(total, int) or total < 0):
            errors.append("total が 0 以上の整数か null でない: " + sid)
    return errors


def find_image(directory, sid):
    """id の画像のパスを 1 つ返す。ない・2 つ以上・レポジトリの中を指すときは、理由の文を返す（(パス, 理由)）。"""
    found = []
    for ext in IMAGE_EXTS:
        p = os.path.join(directory, "%s.%s" % (sid, ext))
        if os.path.lexists(p):
            found.append(p)
    if not found:
        return None, "画像がない: " + sid
    if len(found) > 1:
        return None, "画像が 2 つ以上ある: " + sid
    p = found[0]
    if _inside_repo(p):
        return None, "画像がレポジトリの中を指す: " + sid
    if not os.path.isfile(p):
        return None, "画像が通常のファイルでない: " + sid
    return p, None


def _fail(msg):
    print("external: " + msg, file=sys.stderr)
    return 1


def _main(argv):
    p = argparse.ArgumentParser(prog="external.py", description="外のサンプルと結果の JSONL から「記録の形」の行を出す")
    p.add_argument("directory")
    p.add_argument("results")
    for key in ("date", "os", "device", "model", "commit"):
        p.add_argument("--" + key, required=True)
    try:
        args = p.parse_args(argv[1:])
    except SystemExit as e:
        return e.code if isinstance(e.code, int) else 2

    directory = args.directory
    list_path = os.path.join(directory, LIST_NAME)
    # 何かを開く前に、レポジトリの中を指すものを断る
    for label, path in (("ディレクトリ", directory), ("一覧", list_path), ("結果のファイル", args.results)):
        if _inside_repo(path):
            return _fail("%sがレポジトリの中を指す。何も読まずに止めた" % label)
    if not os.path.isdir(directory):
        return _fail("ディレクトリがない")

    try:
        with open(list_path, encoding="utf-8") as fh:
            doc = json.load(fh)
    except (OSError, ValueError) as e:
        return _fail("一覧を読めない: %s" % type(e).__name__)
    errors = check_list(doc)
    if errors:
        return _fail("一覧の形が違う: " + "; ".join(errors))
    samples = doc["samples"]

    problems = []
    for s in samples:
        _, why = find_image(directory, s["id"])
        if why:
            problems.append(why)
    if problems:
        return _fail("; ".join(problems))

    try:
        with open(args.results, encoding="utf-8") as fh:
            results = [json.loads(line) for line in fh if line.strip()]
    except (OSError, ValueError) as e:
        return _fail("結果を読めない: %s" % type(e).__name__)
    if not all(isinstance(r, dict) and isinstance(r.get("id"), str) for r in results):
        return _fail("結果の行が id を持つオブジェクトでない")

    try:
        agg = metrics.aggregate(samples, results)
    except ValueError as e:
        return _fail(str(e))
    meta = {k: getattr(args, k) for k in ("date", "os", "device", "model", "commit")}
    return metrics.write_record(agg, meta)


if __name__ == "__main__":
    sys.exit(_main(sys.argv))
