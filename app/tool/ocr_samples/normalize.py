"""比べる前のそろえ方（`.ai/tests/test-plan.md` の「比べる前のそろえ方」）。標準ライブラリだけ。

返す値: 空は None。読めない値は "?" + 元の文字列（どの正解とも一致しない）。
"""
import datetime
import re
import unicodedata


def _nfkc(value):
    return unicodedata.normalize("NFKC", str(value)).strip()


def normalize_amount(raw):
    """合計金額: NFKC にそろえ、¥・円・カンマを外した正の整数。"""
    if raw is None:
        return None
    s = _nfkc(raw)
    if s == "":
        return None
    t = re.sub(r"\s+", "", s).replace("¥", "").replace("円", "").replace(",", "")
    if re.fullmatch(r"[0-9]+", t) and int(t) > 0:
        return int(t)
    return "?" + s


def _iso(year, month, day):
    return datetime.date(year, month, day).isoformat()


def normalize_date(raw):
    """日付: ISO（YYYY-MM-DD）にそろえる。令和は西暦にする。"""
    if raw is None:
        return None
    s = _nfkc(raw)
    if s == "":
        return None
    t = re.sub(r"\s+", "", s)
    try:
        m = re.fullmatch(r"(\d{4})[/-](\d{1,2})[/-](\d{1,2})", t)
        if m:
            return _iso(int(m.group(1)), int(m.group(2)), int(m.group(3)))
        m = re.fullmatch(r"(\d{4})年(\d{1,2})月(\d{1,2})日", t)
        if m:
            return _iso(int(m.group(1)), int(m.group(2)), int(m.group(3)))
        m = re.fullmatch(r"令和(元|\d+)年(\d{1,2})月(\d{1,2})日", t)
        if m:
            n = 1 if m.group(1) == "元" else int(m.group(1))
            if n < 1:  # 令和 0 年はない
                return "?" + s
            return _iso(2018 + n, int(m.group(2)), int(m.group(3)))
        m = re.fullmatch(r"(\d{2})-(\d{1,2})-(\d{1,2})", t)
        if m:
            return _iso(2000 + int(m.group(1)), int(m.group(2)), int(m.group(3)))
    except ValueError:
        pass
    return "?" + s


def normalize_store(raw):
    """店名: NFKC にそろえ、空白を除く。"""
    if raw is None:
        return None
    s = re.sub(r"\s+", "", _nfkc(raw))
    return s if s else None
