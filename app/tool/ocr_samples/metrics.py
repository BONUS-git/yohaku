"""精度の集計（`.ai/tests/test-plan.md` の「指標」）。標準ライブラリだけ。

使い方（層 B のログの JSONL から記録の行を作る）:
  python3 app/tool/ocr_samples/metrics.py <samples.json> <results.jsonl>

samples.json は {"samples": [{id, condition, total, date, store, ...}]}。
JSONL の 1 行は {"id", "total", "date", "store", "ms"}（取れなかった項目は null）。
"""
import json
import os
import statistics
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from normalize import normalize_amount, normalize_date, normalize_store  # noqa: E402

FIELDS = ("total", "date", "store")
_NORMALIZERS = {
    "total": normalize_amount,
    "date": normalize_date,
    "store": normalize_store,
}


def classify(expected, actual):
    """そろえたあとの値を比べ、'match'・'empty'・'wrong' を返す。

    空と空は一致。正解だけ空は誤り。結果だけ空は空。
    """
    if expected is None:
        return "match" if actual is None else "wrong"
    if actual is None:
        return "empty"
    return "match" if expected == actual else "wrong"


def cer(expected, actual):
    """文字誤り率: 編集距離 ÷ 正解の文字数。正解が空のときは None。"""
    if not expected:
        return None
    a, b = expected, actual or ""
    prev = list(range(len(b) + 1))
    for i, ca in enumerate(a, 1):
        cur = [i]
        for j, cb in enumerate(b, 1):
            cur.append(min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (ca != cb)))
        prev = cur
    return prev[-1] / len(a)


def _rates(counts, n):
    return {k: (counts[k] / n if n else 0.0) for k in ("match", "empty", "wrong")}


def aggregate(samples, results):
    sample_ids = [s["id"] for s in samples]
    if len(set(sample_ids)) != len(sample_ids):
        raise ValueError("一覧の id が重なっている")
    result_ids = [r["id"] for r in results]
    if len(set(result_ids)) != len(result_ids):
        raise ValueError("結果の id が重なっている")
    unknown = sorted(set(result_ids) - set(sample_ids))
    if unknown:
        raise ValueError("一覧にない id: " + ", ".join(unknown))
    missing = sorted(set(sample_ids) - set(result_ids))
    if missing:
        raise ValueError("結果にない id: " + ", ".join(missing))

    sample_by_id = {s["id"]: s for s in samples}
    # 実行の順（結果の並び）に並べる。時間の「最初の 1 枚」は、実行の最初の結果
    pairs = [(sample_by_id[r["id"]], r) for r in results]
    first_id = results[0]["id"] if results else None
    out = _summarize(pairs, first_id)
    groups = {}
    for pair in pairs:
        groups.setdefault(pair[0]["condition"], []).append(pair)
    out["by_condition"] = {k: _summarize(groups[k], first_id) for k in sorted(groups)}
    return out


def _summarize(pairs, first_id):
    """(サンプル, 結果) の組の一覧から、項目ごとの数・文字誤り率・3 項目とも一致・時間を出す。

    時間の「最初の 1 枚」は実行全体の最初の結果（モデルの読み込みを含む）。この組の中にあるときだけ first_ms に入れ、
    中央値と最大からは外す。
    """
    counts = {f: {"match": 0, "empty": 0, "wrong": 0} for f in FIELDS}
    cers = []
    all_match = 0
    first_ms = None
    rest = []
    for s, r in pairs:
        ok = True
        for f in FIELDS:
            norm = _NORMALIZERS[f]
            exp, act = norm(s.get(f)), norm(r.get(f))
            c = classify(exp, act)
            counts[f][c] += 1
            ok = ok and c == "match"
            if f == "store":
                v = cer(exp, act)
                if v is not None:
                    cers.append(v)
        all_match += ok
        ms = r.get("ms")
        if r["id"] == first_id:
            first_ms = ms
        elif ms is not None:
            rest.append(ms)

    n = len(pairs)
    return {
        "n": n,
        "fields": {f: dict(counts[f], **{"rate": _rates(counts[f], n)}) for f in FIELDS},
        "store_cer": (sum(cers) / len(cers)) if cers else None,
        "all_match": all_match,
        "all_match_rate": all_match / n if n else 0.0,
        "time": {
            "first_ms": first_ms,
            "median_ms": statistics.median(rest) if rest else None,
            "max_ms": max(rest) if rest else None,
        },
    }


def _fmt(v):
    return "-" if v is None else ("%g" % v)


def format_rows(agg, meta, name=None):
    """「記録の形」の 11 列。meta は date・os・device・model・commit の文字列。

    name を付けると条件ごとの内訳の行で、1 列目（日付）の先頭に条件の名を付ける。
    """
    f = agg["fields"]
    t = agg["time"]
    first = meta.get("date", "")
    if name is not None:
        first = ("%s %s" % (name, first)).strip()

    def trio(x):
        return "%d/%d/%d" % (x["match"], x["empty"], x["wrong"])

    store = trio(f["store"]) + "・" + ("-" if agg["store_cer"] is None else "%.3f" % agg["store_cer"])
    return [
        first,
        meta.get("os", ""),
        meta.get("device", ""),
        meta.get("model", ""),
        meta.get("commit", ""),
        str(agg["n"]),
        trio(f["total"]),
        trio(f["date"]),
        store,
        "%d/%d" % (agg["all_match"], agg["n"]),
        "%s/%s/%s" % (_fmt(t["median_ms"]), _fmt(t["max_ms"]), _fmt(t["first_ms"])),
    ]


def _main(argv):
    if len(argv) != 3:
        print("使い方: metrics.py <samples.json> <results.jsonl>", file=sys.stderr)
        return 2
    with open(argv[1], encoding="utf-8") as fh:
        samples = json.load(fh)["samples"]
    with open(argv[2], encoding="utf-8") as fh:
        results = [json.loads(line) for line in fh if line.strip()]
    agg = aggregate(samples, results)
    print("| " + " | ".join(format_rows(agg, {})) + " |")
    for name, v in agg["by_condition"].items():
        print("| " + " | ".join(format_rows(v, {}, name)) + " |")
    return 0


if __name__ == "__main__":
    sys.exit(_main(sys.argv))
