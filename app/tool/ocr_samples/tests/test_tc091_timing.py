"""TC-091: NFR-009 の時間の集計（timing.py）の点検。値はすべて架空。"""
import json
import os
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
TOOL = os.path.join(HERE, "..")
sys.path.insert(0, TOOL)

import timing  # noqa: E402


def _lines(*pairs):
    return [json.dumps({"source": s, "ms": m}) for s, m in pairs]


def _rows(*pairs):
    return timing.parse_rows(_lines(*pairs))


class Aggregate(unittest.TestCase):
    def test_TC_091_first_is_separated_from_median_and_max(self):
        agg = timing.aggregate(_rows(("camera", 5000), ("camera", 1000), ("camera", 2000), ("camera", 3000)))
        s = agg[timing.ALL]
        self.assertEqual((s["first_ms"], s["median_ms"], s["max_ms"], s["n"]), (5000, 2000, 3000, 4))

    def test_TC_091_even_count_median_and_single_row(self):
        s = timing.aggregate(_rows(("camera", 9), ("camera", 1000), ("camera", 2000)))[timing.ALL]
        self.assertEqual(s["median_ms"], 1500)
        s = timing.aggregate(_rows(("camera", 700)))[timing.ALL]
        self.assertEqual((s["first_ms"], s["median_ms"], s["max_ms"], s["verdict"]), (700, None, None, "-"))
        row = timing.format_row(timing.ALL, s, {})
        self.assertEqual(row[6], "-/-/700")

    def test_TC_091_first_goes_only_to_first_rows_source(self):
        agg = timing.aggregate(
            _rows(("picker", 4000), ("camera", 1000), ("picker", 2000), ("camera", 3000), ("picker", 2500))
        )
        self.assertEqual(agg["picker"]["first_ms"], 4000)
        self.assertEqual(agg["picker"]["median_ms"], 2250)
        self.assertEqual(agg["picker"]["max_ms"], 2500)
        self.assertEqual(agg["picker"]["n"], 3)
        self.assertIsNone(agg["camera"]["first_ms"])
        self.assertEqual(agg["camera"]["median_ms"], 2000)
        self.assertEqual(agg["camera"]["max_ms"], 3000)

    def test_TC_091_source_absent_has_no_row(self):
        agg = timing.aggregate(_rows(("camera", 1), ("camera", 2)))
        self.assertEqual(list(agg), [timing.ALL, "camera"])

    def test_TC_091_three_second_boundary(self):
        at = timing.aggregate(_rows(("camera", 9000), ("camera", 3000)))[timing.ALL]
        over = timing.aggregate(_rows(("camera", 9000), ("camera", 3001)))[timing.ALL]
        self.assertEqual(at["verdict"], "以内")
        self.assertEqual(over["verdict"], "超えた")
        self.assertEqual(timing.format_row(timing.ALL, at, {})[7:], ["以内", "-"])
        self.assertEqual(timing.format_row(timing.ALL, over, {})[7:], ["超えた", "要"])

    def test_TC_091_row_has_nine_columns(self):
        s = timing.aggregate(_rows(("camera", 5000), ("camera", 1000)))[timing.ALL]
        meta = {"date": "2099-01-01", "os": "OS甲 1", "device": "機種A", "commit": "abc1234"}
        row = timing.format_row(timing.ALL, s, meta)
        self.assertEqual(
            row, ["2099-01-01", "OS甲 1", "機種A", "abc1234", "すべて", "2", "1000/1000/5000", "以内", "-"]
        )


class Parse(unittest.TestCase):
    def test_TC_091_bad_input_is_refused(self):
        bad = [
            ['{"source": "camera"}'],
            ['{"source": "camera", "ms": null}'],
            ['{"source": "camera", "ms": -1}'],
            ['{"source": "camera", "ms": NaN}'],
            ['{"source": "camera", "ms": true}'],
            ['{"source": "camera", "ms": "10"}'],
            ['{"source": "video", "ms": 10}'],
            ['{"ms": 10}'],
            ["{broken"],
            ["[1, 2]"],
            [],
            ["", "  "],
        ]
        for lines in bad:
            with self.assertRaises(ValueError, msg=repr(lines)):
                timing.parse_rows(lines)

    def test_TC_091_zero_ms_and_float_are_accepted(self):
        rows = _rows(("camera", 0), ("picker", 12.5))
        self.assertEqual([r["ms"] for r in rows], [0, 12.5])


class Cli(unittest.TestCase):
    ARGS = ["--date", "2099-01-01", "--os", "OS甲 1", "--device", "機種A", "--commit", "abc1234"]

    def _run(self, lines, args=None):
        with tempfile.TemporaryDirectory() as d:
            path = os.path.join(d, "results.jsonl")
            with open(path, "w", encoding="utf-8") as fh:
                fh.write("\n".join(lines) + "\n")
            return subprocess.run(
                [sys.executable, os.path.join(TOOL, "timing.py"), path] + (self.ARGS if args is None else args),
                capture_output=True,
                text=True,
                encoding="utf-8",
            )

    def test_TC_091_cli_fills_nine_columns(self):
        lines = _lines(
            *[("camera", 4000)] + [("camera", 1000 + i) for i in range(3)] + [("picker", 900 + i) for i in range(4)]
        )
        r = self._run(lines)
        self.assertEqual(r.returncode, 0, r.stderr)
        out = [l for l in r.stdout.splitlines() if l.strip()]
        self.assertEqual(len(out), 3)
        for l in out:
            cells = [c.strip() for c in l.strip().strip("|").split("|")]
            self.assertEqual(len(cells), 9, l)
            self.assertTrue(all(cells), l)
        self.assertIn("すべて", out[0])
        self.assertEqual(r.stderr, "")

    def test_TC_091_cli_refuses_bad_input(self):
        r = self._run(['{"source": "camera", "ms": -5}'])
        self.assertEqual(r.returncode, 1)
        self.assertIn("ms", r.stderr)
        self.assertEqual(r.stdout, "")

    def test_TC_091_cli_missing_argument_fails(self):
        r = self._run(_lines(("camera", 1)), args=["--date", "2099-01-01"])
        self.assertNotEqual(r.returncode, 0)

    def test_TC_091_cli_over_limit_prints_guidance(self):
        r = self._run(_lines(("camera", 1), ("camera", 3500), ("camera", 3600)))
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("RK-001", r.stderr)
        self.assertIn("要", r.stdout)


if __name__ == "__main__":
    unittest.main()
