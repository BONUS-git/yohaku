"""tests/ の unittest を動かし、JUnit XML を test-results/ocr-samples.xml に書く。

テストが 0 件・名前に TC がないテストがある・失敗があるときは 1 で終わる。
skip・期待した失敗・期待しない成功も失敗に数える（skip にしない）。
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


def run_suite(tests):
    """テストの一覧を動かし、(JUnit の testsuite 要素, 失敗の数) を返す。

    失敗・エラー・skip・期待した失敗・期待しない成功は、どれも失敗に数える。
    """
    cases = []
    failed = 0
    failures = 0
    skipped = 0
    errors = 0
    for t in tests:
        result = unittest.TestResult()
        start = time.time()
        t.run(result)
        case = ET.Element(
            "testcase",
            classname="%s.%s" % (type(t).__module__, type(t).__name__),
            name=_tc_name(t) or t._testMethodName,
            time="%.3f" % (time.time() - start),
        )
        bad = False
        for _, tb in result.failures:
            ET.SubElement(case, "failure", message="failure").text = tb
            failures += 1
            bad = True
        for _, tb in result.errors:
            ET.SubElement(case, "error", message="error").text = tb
            errors += 1
            bad = True
        for _, reason in result.skipped:
            ET.SubElement(case, "skipped", message=str(reason))
            skipped += 1
            bad = True
        for _, tb in result.expectedFailures:
            ET.SubElement(case, "failure", message="期待した失敗").text = tb
            failures += 1
            bad = True
        for _ in result.unexpectedSuccesses:
            ET.SubElement(case, "failure", message="期待しない成功")
            failures += 1
            bad = True
        if bad:
            failed += 1
        cases.append(case)

    root = ET.Element(
        "testsuite",
        name="ocr-samples",
        tests=str(len(cases)),
        failures=str(failures),
        errors=str(errors),
        skipped=str(skipped),
    )
    root.extend(cases)
    return root, failed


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

    root, failed = run_suite(tests)
    for case in root:
        if len(case):
            print("FAIL %s.%s (%s)" % (case.get("classname"), case.get("name"), case[0].tag), file=sys.stderr)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    ET.ElementTree(root).write(OUT, encoding="utf-8", xml_declaration=True)
    print("ocr_samples: %d 件中 %d 件が失敗（%s）" % (len(root), failed, os.path.relpath(OUT, ROOT)))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
