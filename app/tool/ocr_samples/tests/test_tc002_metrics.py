import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))

from metrics import aggregate, cer, classify, format_rows  # noqa: E402
from normalize import normalize_amount, normalize_date, normalize_store  # noqa: E402


class Metrics(unittest.TestCase):
    def test_TC_002_classify_empty_cases(self):
        self.assertEqual(classify(None, None), "match")
        self.assertEqual(classify("店A", None), "empty")
        self.assertEqual(classify(None, "店A"), "wrong")
        self.assertEqual(classify("店A", "店B"), "wrong")

    def test_TC_002_amount_normalized(self):
        self.assertEqual(normalize_amount("１，２３４円"), 1234)
        self.assertEqual(normalize_amount("¥500"), 500)
        self.assertEqual(normalize_amount(""), None)
        self.assertEqual(normalize_amount("0"), "?0")
        self.assertEqual(classify(normalize_amount(1234), normalize_amount("１，２３４円")), "match")

    def test_TC_002_date_era_boundaries(self):
        self.assertEqual(normalize_date("令和80年12月31日"), "2098-12-31")
        self.assertEqual(normalize_date("令和81年1月1日"), "2099-01-01")
        self.assertEqual(normalize_date("令和元年5月1日"), "2019-05-01")
        self.assertEqual(normalize_date("99-01-04"), "2099-01-04")
        self.assertEqual(normalize_date("2099/01/04"), "2099-01-04")
        self.assertEqual(normalize_date("2099年1月4日"), "2099-01-04")

    def test_TC_002_impossible_date_is_wrong(self):
        v = normalize_date("2099/02/30")
        self.assertTrue(v.startswith("?"))
        self.assertEqual(classify("2099-02-28", v), "wrong")

    def test_TC_002_store_normalized_and_cer(self):
        self.assertEqual(classify(normalize_store("店A"), normalize_store("店 Ａ")), "match")
        self.assertEqual(cer("店A", "店B"), 0.5)
        self.assertEqual(cer("店A", None), 1.0)
        self.assertIsNone(cer(None, "店A"))

    def _samples(self):
        return [
            {"id": "a", "condition": "plain", "total": 1234, "date": "2099-01-04", "store": "店A"},
            {"id": "b", "condition": "plain", "total": 500, "date": None, "store": "店B"},
            {"id": "c", "condition": "blur", "total": 99, "date": "2099-01-05", "store": None},
            {"id": "d", "condition": "blur", "total": 7, "date": "2099-01-06", "store": "店C"},
        ]

    def _results(self):
        return [
            {"id": "a", "total": "１，２３４円", "date": "2099/01/04", "store": "店 A", "ms": 900},
            {"id": "b", "total": "500", "date": None, "store": "店X", "ms": 100},
            {"id": "c", "total": None, "date": "2099-01-05", "store": "店A", "ms": 300},
            {"id": "d", "total": "8", "date": "99-01-06", "store": None, "ms": 200},
        ]

    def test_TC_002_aggregate(self):
        agg = aggregate(self._samples(), self._results())
        self.assertEqual(agg["n"], 4)
        t = agg["fields"]["total"]
        self.assertEqual((t["match"], t["empty"], t["wrong"]), (2, 1, 1))
        d = agg["fields"]["date"]
        self.assertEqual((d["match"], d["empty"], d["wrong"]), (4, 0, 0))
        s = agg["fields"]["store"]
        self.assertEqual((s["match"], s["empty"], s["wrong"]), (1, 1, 2))
        self.assertEqual(agg["all_match"], 1)
        self.assertEqual(agg["by_condition"]["plain"]["all_match"], 1)
        self.assertEqual(agg["by_condition"]["blur"]["all_match"], 0)
        self.assertAlmostEqual(agg["store_cer"], (0.0 + 0.5 + 1.0) / 3)
        self.assertEqual(agg["time"], {"first_ms": 900, "median_ms": 200, "max_ms": 300})

    def test_TC_002_aggregate_by_condition_has_the_same_breakdown(self):
        agg = aggregate(self._samples(), self._results())
        plain, blur = agg["by_condition"]["plain"], agg["by_condition"]["blur"]
        self.assertEqual(plain["n"], 2)
        for key, want in (("total", (2, 0, 0)), ("date", (2, 0, 0)), ("store", (1, 0, 1))):
            f = plain["fields"][key]
            self.assertEqual((f["match"], f["empty"], f["wrong"]), want)
        for key, want in (("total", (0, 1, 1)), ("date", (2, 0, 0)), ("store", (0, 1, 1))):
            f = blur["fields"][key]
            self.assertEqual((f["match"], f["empty"], f["wrong"]), want)
        self.assertEqual(plain["store_cer"], 0.25)
        self.assertEqual(blur["store_cer"], 1.0)
        self.assertEqual(plain["time"], {"first_ms": 900, "median_ms": 100, "max_ms": 100})
        self.assertEqual(blur["time"], {"first_ms": None, "median_ms": 250, "max_ms": 300})

    def test_TC_002_time_first_sample_follows_result_order(self):
        results = list(reversed(self._results()))  # d, c, b, a の順に実行した
        agg = aggregate(self._samples(), results)
        self.assertEqual(agg["time"], {"first_ms": 200, "median_ms": 300, "max_ms": 900})
        self.assertEqual(agg["by_condition"]["blur"]["time"]["first_ms"], 200)
        self.assertIsNone(agg["by_condition"]["plain"]["time"]["first_ms"])

    def test_TC_002_aggregate_rejects_missing_and_unknown_ids(self):
        with self.assertRaises(ValueError):
            aggregate(self._samples(), self._results()[:3])
        extra = self._results() + [{"id": "zz", "total": None, "date": None, "store": None}]
        with self.assertRaises(ValueError):
            aggregate(self._samples(), extra)

    def test_TC_002_format_rows_has_11_columns(self):
        agg = aggregate(self._samples(), self._results())
        row = format_rows(agg, {"date": "2099-01-01", "os": "OS-A"})
        self.assertEqual(len(row), 11)
        self.assertEqual(row[5], "4")
        self.assertEqual(row[6], "2/1/1")
        for name, sub in agg["by_condition"].items():
            sub_row = format_rows(sub, {"date": "2099-01-01"}, name)
            self.assertEqual(len(sub_row), 11)
            self.assertTrue(sub_row[0].startswith(name))
            self.assertEqual(sub_row[5], "2")


if __name__ == "__main__":
    unittest.main()
