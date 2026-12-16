"""撮影（または画像の選択）から確認カードまでの時間の集計（NFR-009。`.ai/tests/test-plan.md` の「NFR-009 の時間の計測」）。
標準ライブラリだけ。

使い方（計測用のビルドのログの JSONL から記録の行を作る）:
  python3 app/tool/ocr_samples/timing.py <results.jsonl> --date D --os "OS・版" --device 機種 --commit C

JSONL の 1 行は {"source": "camera"|"picker", "ms": 0 以上の数}。実行の順に並べる。
1 行目を「最初の 1 枚」（モデルの読み込みを含む）として別に出し、中央値と最大は残りから出す。
断る入力は標準エラーに理由を出して 1 で終わる。3 秒を超えた行があれば、標準エラーに案内を出す（終わりの値は 0）。
"""
import argparse
import json
import os
import statistics
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from metrics import _fmt  # noqa: E402

SOURCES = ("camera", "picker")
LIMIT_MS = 3000
ALL = "すべて"


def parse_rows(lines):
    """JSONL の行（文字列の並び）を [{source, ms}] にする。断る入力は ValueError。"""
    rows = []
    for no, line in enumerate(lines, 1):
        if not line.strip():
            continue
        try:
            r = json.loads(line)
        except ValueError:
            raise ValueError("%d 行目が JSON として壊れている" % no)
        if not isinstance(r, dict):
            raise ValueError("%d 行目がオブジェクトでない" % no)
        src = r.get("source")
        if src not in SOURCES:
            raise ValueError("%d 行目の source が camera・picker のどちらでもない: %r" % (no, src))
        ms = r.get("ms")
        if isinstance(ms, bool) or not isinstance(ms, (int, float)) or ms != ms or ms < 0 or ms == float("inf"):
            raise ValueError("%d 行目の ms が 0 以上の数でない: %r" % (no, ms))
        rows.append({"source": src, "ms": ms})
    if not rows:
        raise ValueError("行が 0 件")
    return rows


def _summarize(rows, first_row):
    first_ms = None
    rest = []
    for r in rows:
        if r is first_row:
            first_ms = r["ms"]
        else:
            rest.append(r["ms"])
    median = statistics.median(rest) if rest else None
    if median is None:
        verdict = "-"
    else:
        verdict = "超えた" if median > LIMIT_MS else "以内"
    return {
        "n": len(rows),
        "median_ms": median,
        "max_ms": max(rest) if rest else None,
        "first_ms": first_ms,
        "verdict": verdict,
    }


def aggregate(rows):
    """全体と取り込み方ごとに集計する。最初の 1 枚は 1 行目の取り込み方の組にだけ入る。"""
    first_row = rows[0]
    out = {ALL: _summarize(rows, first_row)}
    for src in SOURCES:
        group = [r for r in rows if r["source"] == src]
        if group:
            out[src] = _summarize(group, first_row)
    return out


def format_row(name, s, meta):
    """「記録の形」の 9 列。"""
    return [
        meta.get("date", ""),
        meta.get("os", ""),
        meta.get("device", ""),
        meta.get("commit", ""),
        name,
        str(s["n"]),
        "%s/%s/%s" % (_fmt(s["median_ms"]), _fmt(s["max_ms"]), _fmt(s["first_ms"])),
        s["verdict"],
        "要" if s["verdict"] == "超えた" else "-",
    ]


def _main(argv):
    p = argparse.ArgumentParser(prog="timing.py", description="NFR-009 の時間のログから「記録の形」の行を出す")
    p.add_argument("results")
    for key in ("date", "os", "device", "commit"):
        p.add_argument("--" + key, required=True)
    try:
        args = p.parse_args(argv[1:])
    except SystemExit as e:
        return e.code if isinstance(e.code, int) else 2
    try:
        with open(args.results, encoding="utf-8") as fh:
            rows = parse_rows(fh)
    except (OSError, ValueError) as e:
        print("timing: " + str(e), file=sys.stderr)
        return 1
    meta = {k: getattr(args, k) for k in ("date", "os", "device", "commit")}
    agg = aggregate(rows)
    over = False
    for name, s in agg.items():
        print("| " + " | ".join(format_row(name, s, meta)) + " |")
        over = over or s["verdict"] == "超えた"
    if over:
        print("3 秒を超えた行がある: RK-001 の扱いを検討するチケットを切り、番号を「チケット」の列に書く", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(_main(sys.argv))
