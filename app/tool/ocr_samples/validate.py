"""サンプルの一覧（samples.json）と描いた画像の点検（TC-003）。標準ライブラリだけ。

使い方: python3 app/tool/ocr_samples/validate.py
誤りがあれば 1 行ずつ出して 1 で終わる。表示するパスはレポジトリからの相対だけ。
"""
import datetime
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from lines import build_lines  # noqa: E402

ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
SAMPLES_PATH = os.path.join(HERE, "samples.json")
IMAGE_DIR = os.path.join(ROOT, "app", "test_resources", "ocr")

KEYS = (
    "id", "kind", "layout", "condition", "seed", "total", "total_label", "total_comma",
    "total_yen", "date", "date_format", "store", "source", "license",
)
LAYOUTS = {"receipt": ("R1", "R2"), "screenshot": ("S1", "S2")}
RECEIPT_CONDITIONS = ("plain", "tilt", "blur", "uneven", "faded", "wrinkle")
LABELS = ("合計", "お買上計", "お支払金額", "ご請求額")
DATE_FORMATS = ("slash", "kanji", "reiwa", "short")
STORE_RE = re.compile(r"店[A-L]")
ID_RE = re.compile(r"[a-z0-9]+(-[a-z0-9]+)*")
PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"
SHA256_RE = re.compile(r"[0-9a-f]{64}")
NOTICE_NAME = "README.md"
MAX_BYTES = 5 * 1024 * 1024  # [assumed]
LICENSE_MARK = "SIL Open Font License"  # render.py の NOTICE にある語
LICENSE_URL = "https://openfontlicense.org/"
EXPECTED = {"total": 60, "receipt": 48, "screenshot": 12, "receipt_group": 4, "screenshot_group": 6, "nulls": 6}

# 個人の情報に見える形（TC-003）。悪い例のテストはこの形をコードの中で組み立てる。
LONG_DIGITS_RE = re.compile(r"\d{7,}")
PHONE_RE = re.compile(r"\d{2,4}-\d{2,4}-\d{3,4}")
BANNED_PARTS = ("@", "http", "〒")
BANNED_WORDS = (
    "tel", "電話", "会員", "カード", "番号", "登録", "県", "市", "区", "町", "村", "丁目", "番地",
)


def _strings(node):
    if isinstance(node, str):
        yield node
    elif isinstance(node, dict):
        for k, v in node.items():
            for s in _strings(k):
                yield s
            for s in _strings(v):
                yield s
    elif isinstance(node, (list, tuple)):
        for v in node:
            for s in _strings(v):
                yield s


def scan_personal_info(strings, where):
    """個人の情報に見える形の文字列を、誤りの一覧にして返す（値そのものは出さない）。"""
    errors = []
    for s in strings:
        no_comma = s.replace(",", "")
        low = s.lower()
        if LONG_DIGITS_RE.search(no_comma):
            errors.append("%s: 7 桁以上の数字の並び" % where)
        if PHONE_RE.search(s):
            errors.append("%s: 電話の形" % where)
        for part in BANNED_PARTS:
            if part in low:
                errors.append("%s: 載せない記号・語（%s）" % (where, part))
        for word in BANNED_WORDS:
            if word in low:
                errors.append("%s: 載せない語（%s）" % (where, word))
    return errors


def _valid_date(text):
    try:
        d = datetime.datetime.strptime(text, "%Y-%m-%d").date()
    except (TypeError, ValueError):
        return False
    return d.year == 2099


def _check_sample(s):
    errors = []
    sid = s.get("id", "?") if isinstance(s, dict) else "?"
    if not isinstance(s, dict) or tuple(sorted(s)) != tuple(sorted(KEYS)):
        return ["%s: 項目の組が決まりと違う" % sid]
    if not (isinstance(sid, str) and ID_RE.fullmatch(sid)):
        errors.append("%s: id の形" % sid)
    if s["kind"] not in LAYOUTS:
        return errors + ["%s: kind" % sid]
    if s["layout"] not in LAYOUTS[s["kind"]]:
        errors.append("%s: layout" % sid)
    allowed = RECEIPT_CONDITIONS if s["kind"] == "receipt" else ("screenshot",)
    if s["condition"] not in allowed:
        errors.append("%s: condition" % sid)
    if not isinstance(s["seed"], int) or isinstance(s["seed"], bool):
        errors.append("%s: seed" % sid)
    total = s["total"]
    if not isinstance(total, int) or isinstance(total, bool) or not 1 <= total <= 123456:
        errors.append("%s: total は 1〜123456 の整数" % sid)
    if s["total_label"] not in LABELS:
        errors.append("%s: total_label" % sid)
    for key in ("total_comma", "total_yen"):
        if not isinstance(s[key], bool):
            errors.append("%s: %s は真偽" % (sid, key))
    if s["date"] is None:
        if s["date_format"] is not None:
            errors.append("%s: date が null なら date_format も null" % sid)
    else:
        if not _valid_date(s["date"]):
            errors.append("%s: date は 2099 年の ISO の日付" % sid)
        if s["date_format"] not in DATE_FORMATS:
            errors.append("%s: date_format" % sid)
    if s["store"] is not None and not (isinstance(s["store"], str) and STORE_RE.fullmatch(s["store"])):
        errors.append("%s: store は「店A」〜「店L」" % sid)
    if s["source"] != "synthetic":
        errors.append("%s: source は synthetic" % sid)
    if s["license"] != "CC0-1.0":
        errors.append("%s: license は CC0-1.0" % sid)
    return errors


def _check_counts(samples):
    errors = []
    ids = [s["id"] for s in samples if isinstance(s, dict) and "id" in s]
    if len(set(ids)) != len(ids):
        errors.append("id が重なっている")
    if len(samples) != EXPECTED["total"]:
        errors.append("枚数が %d でない（%d）" % (EXPECTED["total"], len(samples)))
    ok = [s for s in samples if isinstance(s, dict) and "kind" in s]
    for kind in ("receipt", "screenshot"):
        n = sum(1 for s in ok if s.get("kind") == kind)
        if n != EXPECTED[kind]:
            errors.append("%s が %d 枚でない（%d）" % (kind, EXPECTED[kind], n))
    groups = {}
    for s in ok:
        groups[(s.get("kind"), s.get("layout"), s.get("condition"))] = groups.get(
            (s.get("kind"), s.get("layout"), s.get("condition")), 0
        ) + 1
    for kind, layouts in LAYOUTS.items():
        for layout in layouts:
            conds = RECEIPT_CONDITIONS if kind == "receipt" else ("screenshot",)
            want = EXPECTED["receipt_group"] if kind == "receipt" else EXPECTED["screenshot_group"]
            for cond in conds:
                if groups.get((kind, layout, cond), 0) != want:
                    errors.append("%s・%s・%s が %d 枚でない" % (kind, layout, cond, want))
    nulls = sum(1 for s in ok if s.get("date") is None or s.get("store") is None)
    if nulls != EXPECTED["nulls"]:
        errors.append("日付か店名が null のものが %d 枚でない（%d）" % (EXPECTED["nulls"], nulls))
    return errors


def _check_coverage(samples):
    errors = []
    ok = [s for s in samples if isinstance(s, dict)]
    labels = {s.get("total_label") for s in ok}
    formats = {s.get("date_format") for s in ok}
    digits = {len(str(s["total"])) for s in ok if isinstance(s.get("total"), int)}
    for label in LABELS:
        if label not in labels:
            errors.append("合計の言い方が 1 回も出ない: %s" % label)
    for fmt in DATE_FORMATS:
        if fmt not in formats:
            errors.append("日付の書式が 1 回も出ない: %s" % fmt)
    for d in range(1, 7):
        if d not in digits:
            errors.append("金額の桁が 1 回も出ない: %d" % d)
    return errors


def _check_images(samples, image_dir):
    errors = []
    names = set()
    for s in samples:
        name = s["id"] + ".png"
        names.add(name)
        path = os.path.join(image_dir, name)
        try:
            with open(path, "rb") as fh:
                head = fh.read(len(PNG_SIGNATURE))
        except OSError:
            errors.append("画像がない: %s" % name)
            continue
        if head != PNG_SIGNATURE:
            errors.append("PNG でない: %s" % name)
    if os.path.isdir(image_dir):
        for name in sorted(os.listdir(image_dir)):
            if name.lower().endswith(".png") and name not in names:
                errors.append("一覧にない画像: %s" % name)
    return errors


def validate(doc, image_dir=None, lines_path=None):
    """誤りの文字列の一覧を返す。image_dir を渡すと画像を、lines_path を渡すと lines.json を確かめる。"""
    if not isinstance(doc, dict) or not isinstance(doc.get("samples"), list):
        return ["samples.json の形が違う（samples の一覧がない）"]
    samples = doc["samples"]
    errors = []
    font = doc.get("font")
    if not (isinstance(font, dict) and font.get("name") and font.get("file") and "sha256" in font):
        errors.append("font に name・file・sha256 がない")
    elif font["sha256"] is not None and not (
        isinstance(font["sha256"], str) and SHA256_RE.fullmatch(font["sha256"])
    ):
        errors.append("font.sha256 の形（null か小文字 64 桁の16進数）")
    for s in samples:
        errors.extend(_check_sample(s))
    errors.extend(_check_counts(samples))
    errors.extend(_check_coverage(samples))
    # フォントの SHA-256（16 進数）は数字が続くことがあるので、値の点検から外す
    scanned = dict(doc, font={k: v for k, v in (font.items() if isinstance(font, dict) else []) if k != "sha256"})
    errors.extend(scan_personal_info(_strings(scanned), "samples.json"))
    good = [s for s in samples if not _check_sample(s)]
    built = {}
    for s in good:
        built[s["id"]] = build_lines(s)
        errors.extend(scan_personal_info(built[s["id"]], "描く行（%s）" % s["id"]))
    if image_dir is not None and not errors:
        errors.extend(_check_images(good, image_dir))
    if lines_path is not None and os.path.exists(lines_path):
        with open(lines_path, encoding="utf-8") as fh:
            saved = json.load(fh)
        if saved != built:
            errors.append("lines.json が一覧と合わない（render.py で作り直す）")
        errors.extend(scan_personal_info(_strings(saved), "lines.json"))
    return errors


def _check_files(doc, image_dir):
    """置き場のファイルの種類: 決まった名前だけ・通常のファイルだけ（シンボリックリンクなし）・1 ファイル 5 MB まで [assumed]。"""
    errors = []
    samples = doc.get("samples") if isinstance(doc, dict) else None
    want = {"lines.json", NOTICE_NAME}
    if isinstance(samples, list):
        want |= {s["id"] + ".png" for s in samples if isinstance(s, dict) and isinstance(s.get("id"), str)}
    try:
        names = sorted(os.listdir(image_dir))
    except OSError:
        return errors
    for name in names:
        path = os.path.join(image_dir, name)
        if name not in want:
            errors.append("余計なファイル: %s" % name)
        elif os.path.islink(path) or not os.path.isfile(path):
            errors.append("通常のファイルでない: %s" % name)
        elif os.path.getsize(path) > MAX_BYTES:
            errors.append("5 MB を超える: %s" % name)
    return errors


def check_image_set(doc, image_dir):
    """描いた画像があるときに要るもの: lines.json・ライセンスの表示・固定したフォントの sha256。"""
    errors = []
    errors.extend(_check_files(doc, image_dir))
    if not os.path.isfile(os.path.join(image_dir, "lines.json")):
        errors.append("lines.json がない")
    notice = os.path.join(image_dir, NOTICE_NAME)
    try:
        with open(notice, encoding="utf-8") as fh:
            text = fh.read()
    except (OSError, UnicodeDecodeError):
        errors.append("%s がない（読めない）" % NOTICE_NAME)
    else:
        if LICENSE_MARK not in text:
            errors.append("%s にフォントのライセンスの表示がない" % NOTICE_NAME)
        # ライセンスの案内の URL だけは点検から外す（render.py の NOTICE にある）
        errors.extend(scan_personal_info(text.replace(LICENSE_URL, "").splitlines(), NOTICE_NAME))
    font = doc.get("font") if isinstance(doc, dict) else None
    if not (isinstance(font, dict) and font.get("sha256") is not None):
        errors.append("font.sha256 が固定されていない")
    return errors


def validate_repo():
    """レポジトリの一覧を点検する。画像のディレクトリがあれば画像も確かめる。"""
    with open(SAMPLES_PATH, encoding="utf-8") as fh:
        doc = json.load(fh)
    image_dir = IMAGE_DIR if os.path.isdir(IMAGE_DIR) else None
    errors = validate(doc, image_dir, os.path.join(IMAGE_DIR, "lines.json"))
    if image_dir is not None:
        errors.extend(check_image_set(doc, image_dir))
    return errors


def main():
    errors = validate_repo()
    for e in errors:
        print("validate: " + e, file=sys.stderr)
    if not errors:
        print("validate: ok（%s）" % os.path.relpath(SAMPLES_PATH, ROOT))
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
