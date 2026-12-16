"""TC-090: 計測のテストの走らせ方（run_tests.py）の点検。skip などを通ったことにしない。"""
import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))

import run_tests  # noqa: E402


def _sample_class():
    """run_suite に渡すためだけの TestCase。関数の中で作り、unittest の探索に拾われないようにする。"""

    class Sample(unittest.TestCase):
        def test_TC_901_passes(self):
            pass

        def test_TC_902_fails(self):
            self.fail("わざと")

        def test_TC_903_errors(self):
            raise RuntimeError("わざと")

        def test_TC_904_skipped(self):
            self.skipTest("わざと")

        @unittest.expectedFailure
        def test_TC_905_expected_failure(self):
            self.fail("わざと")

        @unittest.expectedFailure
        def test_TC_906_unexpected_success(self):
            pass

        def test_no_tc_in_name(self):
            pass

    return Sample


def _run(*names):
    cls = _sample_class()
    return run_tests.run_suite([cls(n) for n in names])


class Runner(unittest.TestCase):
    def _kinds(self, root):
        return {c.get("name"): [x.tag for x in c] for c in root}

    def test_TC_090_passing_test_is_clean(self):
        root, failed = _run("test_TC_901_passes")
        self.assertEqual(failed, 0)
        self.assertEqual(self._kinds(root), {"test_TC-901_passes": []})
        self.assertEqual((root.get("failures"), root.get("errors"), root.get("skipped")), ("0", "0", "0"))

    def test_TC_090_failure_error_skip_and_xfail_all_count_as_failed(self):
        for name, tag in (
            ("test_TC_902_fails", "failure"),
            ("test_TC_903_errors", "error"),
            ("test_TC_904_skipped", "skipped"),
            ("test_TC_905_expected_failure", "failure"),
            ("test_TC_906_unexpected_success", "failure"),
        ):
            root, failed = _run(name)
            self.assertEqual(failed, 1, name)
            self.assertEqual(list(self._kinds(root).values()), [[tag]], name)

    def test_TC_090_suite_attributes_and_classname(self):
        root, failed = _run("test_TC_901_passes", "test_TC_903_errors", "test_TC_904_skipped")
        self.assertEqual(failed, 2)
        self.assertEqual(root.get("tests"), "3")
        self.assertEqual(root.get("errors"), "1")
        self.assertEqual(root.get("skipped"), "1")
        self.assertEqual(root.get("failures"), "0")
        for c in root:
            self.assertTrue(c.get("classname").endswith(".Sample"), c.get("classname"))
            self.assertTrue(c.get("classname").startswith("test_tc090_runner"), c.get("classname"))

    def test_TC_090_name_without_tc_number_is_found(self):
        cls = _sample_class()
        self.assertIsNone(run_tests._tc_name(cls("test_no_tc_in_name")))
        self.assertEqual(run_tests._tc_name(cls("test_TC_901_passes")), "test_TC-901_passes")


if __name__ == "__main__":
    unittest.main()
