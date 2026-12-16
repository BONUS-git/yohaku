"""層 A（読み取りの規則の確かめ）に渡す入力 `cases.json` を作る・点検する（標準ライブラリだけ）。

入力は「完全に読めたときの文字の行」（`lines.build_lines`）と正解（合計金額・日付・店名。ない項目は null）。
OCR は通さない。TC-001（`app/test/ocr/` の `flutter test`）はこのファイルを読むだけで、Python を呼ばない。

使い方:
  python3 app/tool/ocr_samples/layer_a.py           cases.json を書く
  python3 app/tool/ocr_samples/layer_a.py --check   cases.json が一覧と合うか点検する（0 か 1 で終わる）
一覧が validate.validate に通らないときは、何も書かずに 1 で終わる。
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from lines import build_lines  # noqa: E402
import validate  # noqa: E402

ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
CASES_PATH = os.path.join(ROOT, "app", "test_resources", "ocr_layer_a", "cases.json")


def build_cases(doc):
    """samples.json の各件に、id・行・正解を付けた一覧（samples.json と同じ順）。"""
    cases = []
    for s in doc["samples"]:
        cases.append(
            {
                "id": s["id"],
                "lines": build_lines(s),
                "expected": {"total": s["total"], "date": s["date"], "store": s["store"]},
            }
        )
    return {"cases": cases}


def dumps(cases_doc):
    """決まった形の文字列。同じ入力なら 1 バイトも変わらない。"""
    return json.dumps(cases_doc, ensure_ascii=False, indent=2, sort_keys=True) + "\n"


def check(doc, path):
    """誤りの文字列の一覧を返す。ファイルがない・中身が一覧と合わない・個人の情報に見える形がある、を断る。"""
    try:
        with open(path, "rb") as fh:
            raw = fh.read()
    except OSError:
        return ["cases.json がない（layer_a.py で作る）"]
    try:
        saved = json.loads(raw.decode("utf-8"))
    except (UnicodeDecodeError, ValueError):
        return ["cases.json が読めない（layer_a.py で作り直す）"]
    errors = []
    if raw.decode("utf-8") != dumps(build_cases(doc)):
        errors.append("cases.json が一覧と合わない（layer_a.py で作り直す）")
    errors.extend(validate.scan_personal_info(validate._strings(saved), "cases.json"))
    return errors


def _load():
    with open(validate.SAMPLES_PATH, encoding="utf-8") as fh:
        return json.load(fh)


def main(argv):
    doc = _load()
    errors = validate.validate(doc)
    if errors:
        for e in errors:
            print("layer_a: " + e, file=sys.stderr)
        return 1
    if "--check" in argv:
        errors = check(doc, CASES_PATH)
        for e in errors:
            print("layer_a: " + e, file=sys.stderr)
        if not errors:
            print("layer_a: ok（%s）" % os.path.relpath(CASES_PATH, ROOT))
        return 1 if errors else 0
    os.makedirs(os.path.dirname(CASES_PATH), exist_ok=True)
    with open(CASES_PATH, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(dumps(build_cases(doc)))
    print("layer_a: 書いた（%s）" % os.path.relpath(CASES_PATH, ROOT))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
