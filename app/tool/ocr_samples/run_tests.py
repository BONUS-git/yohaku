"""tests/ の unittest を動かし、JUnit XML を test-results/ocr-samples.xml に書く。

テストが 0 件・名前に TC がないテストがある・失敗があるときは 1 で終わる。
"""
import os
import re
import sys
import time
import unittest
import xml.etree.ElementTree as ET

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
OUT = os.path.join(ROOT, "test-results", "ocr-samples.xml")


def _walk(suite):
    for t in suite:
        if isinstance(t, unittest.TestSuite):
            for x in _walk(t):
                yield x
        else:
            yield t


def _tc_name(test):
    name = test._testMethodName
    m = re.search(r"TC_(\d{3})", name)
    if not m:
        return None
    return name.replace("TC_" + m.group(1), "TC-" + m.group(1), 1)


def main():
    suite = unittest.defaultTestLoader.discover(os.path.join(HERE, "tests"), pattern="test_*.py")
    tests = list(_walk(suite))
    if not tests:
        print("ocr_samples: テストが 0 件", file=sys.stderr)
        return 1
    bad = [t.id() for t in tests if _tc_name(t) is None]
    if bad:
        print("ocr_samples: 名前に TC-NNN がないテスト: " + ", ".join(bad), file=sys.stderr)
        return 1

    cases = []
    failed = 0
    for t in tests:
        result = unittest.TestResult()
        start = time.time()
        t.run(result)
        case = ET.Element(
            "testcase",
            classname=type(t).__name__,
            name=_tc_name(t),
            time="%.3f" % (time.time() - start),
        )
        for kind, items in (("failure", result.failures), ("error", result.errors)):
            for _, tb in items:
                ET.SubElement(case, kind, message=kind).text = tb
        if result.failures or result.errors:
            failed += 1
            print("FAIL %s" % t.id(), file=sys.stderr)
        cases.append(case)

    root = ET.Element("testsuite", name="ocr-samples", tests=str(len(cases)), failures=str(failed))
    root.extend(cases)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    ET.ElementTree(root).write(OUT, encoding="utf-8", xml_declaration=True)
    print("ocr_samples: %d 件中 %d 件が失敗（%s）" % (len(cases), failed, os.path.relpath(OUT, ROOT)))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
