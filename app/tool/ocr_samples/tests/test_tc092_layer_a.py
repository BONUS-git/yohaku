"""TC-092: 層 A の入力（layer_a.py が作る cases.json）の点検。値はすべて架空。"""
import copy
import json
import os
import re
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
TOOL = os.path.join(HERE, "..")
sys.path.insert(0, TOOL)

import layer_a  # noqa: E402
import validate  # noqa: E402

# 日付の書式ごとに、行から日付を取る（読み取りの規則そのものではなく、正解が行から取れることの確かめ用）
_DATE_PATTERNS = (
    (re.compile(r"(\d{4})/(\d{2})/(\d{2})"), lambda a, b, c: "%s-%s-%s" % (a, b, c)),
    (re.compile(r"(\d{4})年(\d{1,2})月(\d{1,2})日"), lambda a, b, c: "%s-%02d-%02d" % (a, int(b), int(c))),
    (re.compile(r"令和(\d+)年(\d{1,2})月(\d{1,2})日"), lambda a, b, c: "%d-%02d-%02d" % (int(a) + 2018, int(b), int(c))),
    (re.compile(r"(\d{2})-(\d{2})-(\d{2})"), lambda a, b, c: "20%s-%s-%s" % (a, b, c)),
)


def _load():
    with open(validate.SAMPLES_PATH, encoding="utf-8") as fh:
        return json.load(fh)


def _date_from(lines):
    for line in lines:
        for pattern, conv in _DATE_PATTERNS:
            m = pattern.search(line)
            if m:
                return conv(*m.groups())
    return None


def _store_from(lines):
    for line in lines:
        m = re.search(r"店[A-L]", line)
        if m:
            return m.group(0)
    return None


def _total_from(lines, label):
    for line in lines:
        if line.startswith(label + " "):
            return int(re.sub(r"[¥,]", "", line[len(label) + 1:]))
    return None


def _run_main(*argv):
    return subprocess.run(
        [sys.executable, "-I", os.path.join(TOOL, "layer_a.py")] + list(argv),
        capture_output=True,
        text=True,
    )


class LayerAInput(unittest.TestCase):
    def test_TC_092_repository_cases_match_rebuilt(self):
        self.assertEqual(layer_a.check(_load(), layer_a.CASES_PATH), [])

    def test_TC_092_rebuild_is_deterministic(self):
        doc = _load()
        self.assertEqual(layer_a.dumps(layer_a.build_cases(doc)), layer_a.dumps(layer_a.build_cases(copy.deepcopy(doc))))

    def test_TC_092_sixty_cases_in_samples_order_with_unique_ids(self):
        doc = _load()
        cases = layer_a.build_cases(doc)["cases"]
        ids = [c["id"] for c in cases]
        self.assertEqual(ids, [s["id"] for s in doc["samples"]])
        self.assertEqual(len(ids), 60)
        self.assertEqual(len(set(ids)), 60)

    def test_TC_092_expected_values_are_readable_from_lines(self):
        doc = _load()
        for sample, case in zip(doc["samples"], layer_a.build_cases(doc)["cases"]):
            exp = case["expected"]
            self.assertEqual(exp["total"], _total_from(case["lines"], sample["total_label"]), case["id"])
            self.assertEqual(exp["date"], _date_from(case["lines"]), case["id"])
            self.assertEqual(exp["store"], _store_from(case["lines"]), case["id"])

    def test_TC_092_missing_values_have_null_expected(self):
        doc = _load()
        cases = layer_a.build_cases(doc)["cases"]
        nulls = 0
        for sample, case in zip(doc["samples"], cases):
            if sample["date"] is None:
                nulls += 1
                self.assertIsNone(case["expected"]["date"])
            if sample["store"] is None:
                nulls += 1
                self.assertIsNone(case["expected"]["store"])
            self.assertIsInstance(case["expected"]["total"], int)
        self.assertEqual(sum(1 for c in cases if None in (c["expected"]["date"], c["expected"]["store"])), 6)
        self.assertGreaterEqual(nulls, 6)

    def test_TC_092_rejects_missing_stale_and_broken_input(self):
        doc = _load()
        good = layer_a.dumps(layer_a.build_cases(doc))
        with tempfile.TemporaryDirectory() as tmp:
            path = os.path.join(tmp, "cases.json")
            self.assertTrue(any("ない" in e for e in layer_a.check(doc, path)))
            for text in (good.replace("店A", "店B", 1), good[:-40], "{", ""):
                with open(path, "w", encoding="utf-8") as fh:
                    fh.write(text)
                self.assertTrue(layer_a.check(doc, path), text[:20])
            with open(path, "wb") as fh:
                fh.write(b"\xff\xfe\x00")
            self.assertTrue(layer_a.check(doc, path))
            with open(path, "w", encoding="utf-8") as fh:
                fh.write(good)
            self.assertEqual(layer_a.check(doc, path), [])
            stale = copy.deepcopy(doc)
            stale["samples"][0]["total"] += 1
            self.assertTrue(any("合わない" in e for e in layer_a.check(stale, path)))

    def test_TC_092_rejects_personal_info_shapes(self):
        doc = _load()
        bad = layer_a.build_cases(doc)
        # 悪い例の形はコードの中で組み立てる（レポジトリに書かない）
        bad["cases"][0]["lines"].append("0" * 3 + "-" + "1" * 4 + "-" + "2" * 4)
        bad["cases"][1]["lines"].append("a" + "@" + "b")
        with tempfile.TemporaryDirectory() as tmp:
            path = os.path.join(tmp, "cases.json")
            with open(path, "w", encoding="utf-8") as fh:
                fh.write(layer_a.dumps(bad))
            errors = layer_a.check(doc, path)
        self.assertTrue(any("電話の形" in e for e in errors))
        self.assertTrue(any("載せない記号" in e for e in errors))

    def test_TC_092_check_exit_codes(self):
        ok = _run_main("--check")
        self.assertEqual(ok.returncode, 0, ok.stderr)
        self.assertIn("layer_a: ok", ok.stdout)
        self.assertNotIn(os.path.expanduser("~"), ok.stdout + ok.stderr)

    def test_TC_092_invalid_samples_stop_without_writing(self):
        doc = _load()
        doc["samples"].pop()
        errors = validate.validate(doc)
        self.assertTrue(errors)
        # main は一覧が通らないと 1 を返し、書かない（validate をその一覧に差し替えて確かめる）
        with tempfile.TemporaryDirectory() as tmp:
            out = os.path.join(tmp, "cases.json")
            samples = os.path.join(tmp, "samples.json")
            with open(samples, "w", encoding="utf-8") as fh:
                json.dump(doc, fh, ensure_ascii=False)
            old = (validate.SAMPLES_PATH, layer_a.CASES_PATH)
            validate.SAMPLES_PATH, layer_a.CASES_PATH = samples, out
            try:
                self.assertEqual(layer_a.main([]), 1)
                self.assertEqual(layer_a.main(["--check"]), 1)
            finally:
                validate.SAMPLES_PATH, layer_a.CASES_PATH = old
            self.assertFalse(os.path.exists(out))

    def test_TC_092_check_exits_1_when_file_is_stale(self):
        doc = _load()
        with tempfile.TemporaryDirectory() as tmp:
            out = os.path.join(tmp, "cases.json")
            with open(out, "w", encoding="utf-8") as fh:
                fh.write("{}\n")
            old = layer_a.CASES_PATH
            layer_a.CASES_PATH = out
            try:
                self.assertEqual(layer_a.main(["--check"]), 1)
                self.assertEqual(layer_a.main([]), 0)
                self.assertEqual(layer_a.main(["--check"]), 0)
            finally:
                layer_a.CASES_PATH = old
        self.assertEqual(doc, _load())


if __name__ == "__main__":
    unittest.main()
