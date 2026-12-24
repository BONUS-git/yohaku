import copy
import json
import os
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))

import place  # noqa: E402
import validate  # noqa: E402
from lines import build_lines  # noqa: E402
from normalize import normalize_date  # noqa: E402


def _load():
    with open(validate.SAMPLES_PATH, encoding="utf-8") as fh:
        return json.load(fh)


def _has(errors, text):
    return any(text in e for e in errors)


class Samples(unittest.TestCase):
    def test_TC_003_repository_samples_have_no_errors(self):
        self.assertEqual(validate.validate_repo(), [])

    def test_TC_003_wrong_count_and_duplicate_id(self):
        doc = _load()
        doc["samples"].pop()
        self.assertTrue(_has(validate.validate(doc), "枚数"))
        doc = _load()
        doc["samples"][1]["id"] = doc["samples"][0]["id"]
        self.assertTrue(_has(validate.validate(doc), "重なっている"))

    def test_TC_003_value_shapes(self):
        cases = (
            ("store", "店Z", "store"),
            ("store", "ABC", "store"),
            ("date", "2026-01-01", "date"),
            ("date", "2099-02-30", "date"),
            ("total", 0, "total"),
            ("total", 1234567, "total"),
            ("total_label", "金額", "total_label"),
            ("source", "photo", "source"),
            ("license", "", "license"),
        )
        for key, value, word in cases:
            doc = _load()
            doc["samples"][0][key] = value
            self.assertTrue(_has(validate.validate(doc), word), key)

    def test_TC_003_missing_key_is_reported(self):
        doc = _load()
        del doc["samples"][0]["license"]
        self.assertTrue(_has(validate.validate(doc), "項目の組"))

    def test_TC_003_coverage_of_labels_formats_and_digits(self):
        doc = _load()
        for s in doc["samples"]:
            if s["total_label"] == "ご請求額":
                s["total_label"] = "合計"
        self.assertTrue(_has(validate.validate(doc), "合計の言い方"))
        doc = _load()
        for s in doc["samples"]:
            if s["date_format"] == "short":
                s["date_format"] = "slash"
        self.assertTrue(_has(validate.validate(doc), "日付の書式"))
        doc = _load()
        for s in doc["samples"]:
            if s["total"] >= 100000:
                s["total"] = 99999
        self.assertTrue(_has(validate.validate(doc), "金額の桁"))

    def test_TC_003_null_count_is_checked(self):
        doc = _load()
        for s in doc["samples"]:
            if s["store"] is None:
                s["store"] = "店A"
        self.assertTrue(_has(validate.validate(doc), "null"))

    def test_TC_003_personal_info_shapes_are_rejected(self):
        bad = {
            "long digits": "9" * 8,
            "long digits with commas": ",".join(["123", "456", "789"]),
            "phone": "-".join(["12", "3456", "7890"]),
            "mail": "a" + "@" + "b",
            "url": "ht" + "tp",
            "postal mark": "〒",
            "word": "会員",
        }
        for name, text in bad.items():
            doc = _load()
            doc["samples"][0]["total_label"] = text
            errors = validate.validate(doc)
            self.assertTrue(_has(errors, "samples.json"), name)
        self.assertEqual(validate.scan_personal_info(["店A", "品目1 1,234", "2099/01/04"], "x"), [])
        self.assertTrue(validate.scan_personal_info(["9" * 7], "x"))
        self.assertEqual(validate.scan_personal_info(["9" * 6], "x"), [])

    def test_TC_003_drawn_lines_are_scanned(self):
        sample = _load()["samples"][0]
        lines = build_lines(sample)
        self.assertTrue(lines)
        self.assertEqual(validate.scan_personal_info(lines, "x"), [])

    def test_TC_003_build_lines_values_and_nulls(self):
        by_id = {s["id"]: s for s in _load()["samples"]}
        full = by_id["r1-plain-3"]
        text = "\n".join(build_lines(full))
        self.assertIn(full["store"], text)
        self.assertIn("お支払金額", text)
        self.assertIn("2099年3月3日", text)
        no_date = by_id["r1-plain-4"]
        self.assertTrue(all("2099" not in x for x in build_lines(no_date)))
        no_store = by_id["r1-blur-3"]
        self.assertTrue(all("店" not in x for x in build_lines(no_store)))

    def test_TC_003_every_date_format_reads_back_to_the_iso_date(self):
        for s in _load()["samples"]:
            if s["date"] is None:
                continue
            drawn = [x for x in build_lines(s) if x.count("/") == 2 or "年" in x and "月" in x or x.count("-") == 2]
            self.assertTrue(drawn, s["id"])
            self.assertEqual(normalize_date(drawn[0].split()[-1]), s["date"], s["id"])

    def test_TC_003_image_files_are_checked(self):
        doc = _load()
        with tempfile.TemporaryDirectory() as tmp:
            self.assertTrue(_has(validate.validate(doc, tmp), "画像がない"))
            for s in doc["samples"]:
                with open(os.path.join(tmp, s["id"] + ".png"), "wb") as fh:
                    fh.write(validate.PNG_SIGNATURE + b"0")
            self.assertEqual(validate.validate(doc, tmp), [])
            with open(os.path.join(tmp, "extra.png"), "wb") as fh:
                fh.write(validate.PNG_SIGNATURE)
            self.assertTrue(_has(validate.validate(doc, tmp), "一覧にない画像"))
            os.remove(os.path.join(tmp, "extra.png"))
            with open(os.path.join(tmp, doc["samples"][0]["id"] + ".png"), "wb") as fh:
                fh.write(b"not a png")
            self.assertTrue(_has(validate.validate(doc, tmp), "PNG でない"))

    def test_TC_003_saved_lines_must_match(self):
        doc = _load()
        built = {s["id"]: build_lines(s) for s in doc["samples"]}
        with tempfile.TemporaryDirectory() as tmp:
            path = os.path.join(tmp, "lines.json")
            with open(path, "w", encoding="utf-8") as fh:
                json.dump(built, fh, ensure_ascii=False)
            self.assertEqual(validate.validate(doc, None, path), [])
            changed = copy.deepcopy(built)
            changed[doc["samples"][0]["id"]].append("品目1 1")
            with open(path, "w", encoding="utf-8") as fh:
                json.dump(changed, fh, ensure_ascii=False)
            self.assertTrue(_has(validate.validate(doc, None, path), "lines.json"))

    def test_TC_003_font_hash_shape(self):
        for ok in (None, "0" * 64, "ab" * 32):
            doc = _load()
            doc["font"]["sha256"] = ok
            self.assertFalse(_has(validate.validate(doc), "sha256"), ok)
        for bad in ("abc", "A" * 64, "0" * 65, 5):
            doc = _load()
            doc["font"]["sha256"] = bad
            self.assertTrue(_has(validate.validate(doc), "sha256 の形"), bad)

    def test_TC_003_image_set_requires_lines_notice_and_font_hash(self):
        doc = _load()
        with tempfile.TemporaryDirectory() as tmp:
            errors = validate.check_image_set(doc, tmp)
            self.assertTrue(_has(errors, "lines.json がない"))
            self.assertTrue(_has(errors, validate.NOTICE_NAME))
            self.assertTrue(_has(errors, "font.sha256"))
            _write_set(tmp, doc)
            doc["font"]["sha256"] = "0" * 64
            self.assertEqual(validate.check_image_set(doc, tmp), [])
            _write(tmp, validate.NOTICE_NAME, "# 画像\n")
            self.assertTrue(_has(validate.check_image_set(doc, tmp), "ライセンス"))

    def test_TC_003_image_set_refuses_extra_symlink_and_oversize_files(self):
        doc = _load()
        doc["font"]["sha256"] = "0" * 64
        with tempfile.TemporaryDirectory() as tmp:
            _write_set(tmp, doc)
            self.assertEqual(validate.check_image_set(doc, tmp), [])
            _write(tmp, ".DS_Store", "x")
            self.assertTrue(_has(validate.check_image_set(doc, tmp), "余計なファイル"))
            os.remove(os.path.join(tmp, ".DS_Store"))
            first = os.path.join(tmp, doc["samples"][0]["id"] + ".png")
            with open(first, "ab") as fh:
                fh.write(b"\0" * (validate.MAX_BYTES + 1))
            self.assertTrue(_has(validate.check_image_set(doc, tmp), "5 MB"))
            os.remove(first)
            target = os.path.join(tmp, "target")
            _write(tmp, "target", "x")
            os.symlink(target, first)
            self.assertTrue(_has(validate.check_image_set(doc, tmp), "通常のファイルでない"))

    def test_TC_003_notice_is_scanned(self):
        doc = _load()
        doc["font"]["sha256"] = "0" * 64
        with tempfile.TemporaryDirectory() as tmp:
            _write_set(tmp, doc)
            phone = "-".join(["12", "3456", "7890"])
            _write(tmp, validate.NOTICE_NAME, NOTICE + phone + "\n")
            self.assertTrue(_has(validate.check_image_set(doc, tmp), "電話の形"))

    def test_TC_003_place_refuses_bad_hand_off(self):
        doc = _load()
        with tempfile.TemporaryDirectory() as tmp:
            src = os.path.join(tmp, "out")
            _write_set(src, doc)
            samples = os.path.join(tmp, "samples.json")
            _write(tmp, "samples.json", json.dumps(doc, ensure_ascii=False))
            dest = os.path.join(tmp, "dest")
            before = open(samples, encoding="utf-8").read()

            def run(sha="0" * 64):
                return place.main([src, "--font-sha256", sha, "--samples", samples, "--dest", dest])

            self.assertEqual(run("abc"), 1)
            _write(src, ".DS_Store", "x")
            self.assertEqual(run(), 1)
            os.remove(os.path.join(src, ".DS_Store"))
            first = doc["samples"][0]["id"] + ".png"
            os.rename(os.path.join(src, first), os.path.join(tmp, first))
            self.assertEqual(run(), 1)
            os.rename(os.path.join(tmp, first), os.path.join(src, first))
            _write(src, "lines.json", "{}")
            self.assertEqual(run(), 1)
            self.assertFalse(os.path.exists(dest))
            self.assertEqual(open(samples, encoding="utf-8").read(), before)

    def test_TC_003_place_refuses_same_source_and_dest(self):
        doc = _load()
        with tempfile.TemporaryDirectory() as tmp:
            src = os.path.join(tmp, "out")
            _write_set(src, doc)
            _write(tmp, "samples.json", json.dumps(doc, ensure_ascii=False))
            samples = os.path.join(tmp, "samples.json")
            before = open(samples, encoding="utf-8").read()
            code = place.main([src, "--font-sha256", "0" * 64, "--samples", samples, "--dest", src])
            self.assertEqual(code, 1)
            self.assertEqual(open(samples, encoding="utf-8").read(), before)

    def test_TC_003_place_copies_and_fixes_font_hash(self):
        doc = _load()
        with tempfile.TemporaryDirectory() as tmp:
            src = os.path.join(tmp, "out")
            _write_set(src, doc)
            _write(tmp, "samples.json", json.dumps(doc, ensure_ascii=False, indent=1))
            samples = os.path.join(tmp, "samples.json")
            dest = os.path.join(tmp, "dest")
            sha = "ab" * 32
            code = place.main([src, "--font-sha256", sha.upper(), "--samples", samples, "--dest", dest])
            self.assertEqual(code, 0)
            self.assertEqual(len(os.listdir(dest)), 62)
            with open(samples, encoding="utf-8") as fh:
                after = json.load(fh)
            self.assertEqual(after["font"]["sha256"], sha)
            after["font"]["sha256"] = None
            self.assertEqual(after, doc)


NOTICE = "# 画像\nフォント: Noto Sans CJK JP（SIL Open Font License 1.1。https://openfontlicense.org/ ）。\n"


def _write(directory, name, text):
    os.makedirs(directory, exist_ok=True)
    with open(os.path.join(directory, name), "w", encoding="utf-8") as fh:
        fh.write(text)


def _write_set(directory, doc):
    """偽の出力: PNG の印だけの画像・正しい lines.json・ライセンスの表示。"""
    os.makedirs(directory, exist_ok=True)
    for s in doc["samples"]:
        with open(os.path.join(directory, s["id"] + ".png"), "wb") as fh:
            fh.write(validate.PNG_SIGNATURE + b"0")
    built = {s["id"]: build_lines(s) for s in doc["samples"]}
    _write(directory, "lines.json", json.dumps(built, ensure_ascii=False))
    _write(directory, validate.NOTICE_NAME, NOTICE)


if __name__ == "__main__":
    unittest.main()
