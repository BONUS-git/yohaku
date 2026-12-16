import copy
import json
import os
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))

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


if __name__ == "__main__":
    unittest.main()
