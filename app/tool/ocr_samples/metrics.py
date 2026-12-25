"""精度の集計（`.ai/tests/test-plan.md` の「指標」）。標準ライブラリだけ。

使い方（層 B のログの JSONL から記録の行を作る）:
  python3 app/tool/ocr_samples/metrics.py <samples.json> <results.jsonl> \\
      --date D --os OS --device 機種 --model モデル --commit C

samples.json は {"samples": [{id, condition, total, date, store, ...}]}。
JSONL の 1 行は {"id", "total", "date", "store", "ms"}（取れなかった項目は null）。
結果にない id と一覧にない id があれば、行を出したうえで標準エラーに id を出し、1 で終わる。
"""
import argparse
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
    """集計する。結果にないサンプルは 3 項目とも誤りに数え、一覧にない結果の id は数えずに並べる。

    返す値の missing_ids・unknown_ids に、その id を並べる。id の重なりは ValueError。
    """
    sample_ids = [s["id"] for s in samples]
    if len(set(sample_ids)) != len(sample_ids):
        raise ValueError("一覧の id が重なっている")
    result_ids = [r["id"] for r in results]
    if len(set(result_ids)) != len(result_ids):
        raise ValueError("結果の id が重なっている")
    known = set(sample_ids)
    unknown = sorted(set(result_ids) - known)
    missing = sorted(known - set(result_ids))

    sample_by_id = {s["id"]: s for s in samples}
    # 実行の順（結果の並び）に並べる。時間の「最初の 1 枚」は、実行の最初の結果
    pairs = [(sample_by_id[r["id"]], r) for r in results if r["id"] in known]
    pairs += [(sample_by_id[i], None) for i in missing]
    first_id = results[0]["id"] if results else None
    out = _summarize(pairs, first_id)
    groups = {}
    for pair in pairs:
        groups.setdefault(pair[0]["condition"], []).append(pair)
    out["by_condition"] = {k: _summarize(groups[k], first_id) for k in sorted(groups)}
    out["missing_ids"] = missing
    out["unknown_ids"] = unknown
    return out


def _ms(r):
    """結果の ms。null は None。数でない・負・真偽値は ValueError。"""
    v = r.get("ms")
    if v is None:
        return None
    if isinstance(v, bool) or not isinstance(v, (int, float)) or v != v or v < 0:
        raise ValueError("ms が 0 以上の数でない: id=%s ms=%r" % (r.get("id"), v))
    return v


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
            exp = norm(s.get(f))
            if r is None:  # 結果にないサンプルは誤り
                c, act = "wrong", None
            else:
                act = norm(r.get(f))
                c = classify(exp, act)
            counts[f][c] += 1
            ok = ok and c == "match"
            if f == "store":
                v = cer(exp, act)
                if v is not None:
                    cers.append(v)
        all_match += ok
        if r is None:
            continue
        ms = _ms(r)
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
    return "-" if v is None else str(int(round(v)))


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
    p = argparse.ArgumentParser(prog="metrics.py", description="層 B の結果から「記録の形」の行を出す")
    p.add_argument("samples")
    p.add_argument("results")
    for key in ("date", "os", "device", "model", "commit"):
        p.add_argument("--" + key, required=True)
    try:
        args = p.parse_args(argv[1:])
    except SystemExit as e:
        return e.code if isinstance(e.code, int) else 2
    with open(args.samples, encoding="utf-8") as fh:
        samples = json.load(fh)["samples"]
    with open(args.results, encoding="utf-8") as fh:
        results = [json.loads(line) for line in fh if line.strip()]
    try:
        agg = aggregate(samples, results)
    except ValueError as e:
        print("metrics: " + str(e), file=sys.stderr)
        return 1
    meta = {k: getattr(args, k) for k in ("date", "os", "device", "model", "commit")}
    return write_record(agg, meta)


def write_record(agg, meta):
    """「記録の形」の行を標準出力に出す。結果にない id・一覧にない id があれば標準エラーに出し、1 を返す。"""
    print("| " + " | ".join(format_rows(agg, meta)) + " |")
    for name, v in agg["by_condition"].items():
        print("| " + " | ".join(format_rows(v, meta, name)) + " |")
    if agg["missing_ids"] or agg["unknown_ids"]:
        if agg["missing_ids"]:
            print("結果にない id（誤りに数えた）: " + ", ".join(agg["missing_ids"]), file=sys.stderr)
        if agg["unknown_ids"]:
            print("一覧にない id（数えなかった）: " + ", ".join(agg["unknown_ids"]), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(_main(sys.argv))
