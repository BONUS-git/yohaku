"""1 枚の画像に描く文字の行を、サンプルの値から作る（標準ライブラリだけ）。

層 A（読み取りの規則の確かめ）は、この行を「完全に読めたときの文字の行」として使う。
画像を描く `render.py` も同じ行を使う。決まった文言はここにだけ置く。
"""

ITEM_NAMES = ("品目1", "品目2", "品目3")


def _money(sample, value, with_yen):
    text = "{:,}".format(value) if sample["total_comma"] else str(value)
    return ("¥" + text) if with_yen else text


def format_date(sample):
    """日付の書式（date_format）に合わせた文字列。date が null なら None。"""
    d = sample.get("date")
    if d is None:
        return None
    year, month, day = (int(x) for x in d.split("-"))
    kind = sample["date_format"]
    if kind == "slash":
        return "%04d/%02d/%02d" % (year, month, day)
    if kind == "kanji":
        return "%d年%d月%d日" % (year, month, day)
    if kind == "reiwa":
        return "令和%d年%d月%d日" % (year - 2018, month, day)
    if kind == "short":
        return "%02d-%02d-%02d" % (year % 100, month, day)
    raise ValueError("知らない日付の書式: %s" % kind)


def _items(sample):
    total = sample["total"]
    if total < 3:
        parts = [total]
    elif total < 6:
        first = total // 2
        parts = [first, total - first]
    else:
        first = total // 3
        parts = [first, first, total - 2 * first]
    return [(ITEM_NAMES[i], v) for i, v in enumerate(parts)]


def build_lines(sample):
    """画像に描く行（上から順）。値のない項目（null）の行は出さない。"""
    total = sample["total"]
    layout = sample["layout"]
    store = sample.get("store")
    date = format_date(sample)
    tendered = (total // 1000 + 1) * 1000
    plain = lambda v: _money(sample, v, False)  # noqa: E731
    total_line = "%s %s" % (sample["total_label"], _money(sample, total, sample["total_yen"]))
    items = ["%s %s" % (n, plain(v)) for n, v in _items(sample)]

    def keep(rows):
        return [r for r in rows if r is not None]

    if layout == "R1":
        return keep(
            [store, date]
            + items
            + [
                "小計 " + plain(total),
                "消費税 " + plain(total // 11),
                total_line,
                "お預り " + plain(tendered),
                "お釣り " + plain(tendered - total),
            ]
        )
    if layout == "R2":
        return keep(
            items
            + [
                "小計 " + plain(total),
                "お預り " + plain(tendered),
                "お釣り " + plain(tendered - total),
                total_line,
                "消費税 " + plain(total // 11),
                date,
                store,
            ]
        )
    if layout == "S1":
        return keep(
            ["ご注文の明細", None if store is None else "店舗 " + store, None if date is None else "ご注文日 " + date]
            + items
            + ["小計 " + plain(total), total_line]
        )
    if layout == "S2":
        return keep(["お支払い完了", store, total_line, date, "小計 " + plain(total)])
    raise ValueError("知らない書式: %s" % layout)
