#!/usr/bin/env python3
"""flutter test --reporter json の出力を JUnit XML に直す（YOH-080・TC-128）。

scripts/checks/flutter_test.sh が使う道具（check.sh が直接動かすものではない）。
次は「通った」と数えず、失敗にして 1 で終わる（XML は書く）:
- 名前に TC の番号（TC-NNN）がないテスト
- skip（skip: のテスト・markTestSkipped）
- 失敗・エラー（読み込みの失敗の隠れたテストを含む）
- 見えるテストが 0 件
- 終わりの印（done）がない・success でない
使い方: python3 -B scripts/flutter_junit.py <json の入力> <JUnit XML の出力>
標準ライブラリだけ・ネットワークなし。
"""
import json
import re
import sys
from xml.sax.saxutils import quoteattr

TC = re.compile(r"TC-\d{3}")


def parse(lines):
    """JSON の行から、(テストの一覧, 全体の失敗の理由の一覧) を返す。テストは (名前, 失敗の理由 or None)。"""
    starts = {}
    errors = {}
    results = {}
    done = None
    for line in lines:
        line = line.strip()
        if not line.startswith("{"):
            continue
        try:
            ev = json.loads(line)
        except ValueError:
            continue
        if not isinstance(ev, dict):
            continue
        t = ev.get("type")
        if t == "testStart":
            test = ev.get("test") or {}
            starts[test.get("id")] = test.get("name", "")
        elif t == "error":
            errors.setdefault(ev.get("testID"), []).append(str(ev.get("error", ""))[:200])
        elif t == "testDone":
            results[ev.get("testID")] = ev
        elif t == "done":
            done = bool(ev.get("success"))
    tests = []
    problems = []
    for tid, name in starts.items():
        ev = results.get(tid)
        hidden = bool(ev and ev.get("hidden"))
        why = None
        if ev is None:
            why = "終わっていない"
        elif tid in errors or ev.get("result") != "success":
            why = "失敗: " + (errors.get(tid) or [str(ev.get("result"))])[0].replace("\n", " ")
        elif ev.get("skipped"):
            why = "skip（通ったと数えない）"
        elif not hidden and not TC.search(name):
            why = "名前に TC の番号がない"
        if hidden:
            if why and why.startswith(("失敗", "終わっていない")):
                problems.append("読み込みの失敗: %s（%s）" % (name, why))
            continue
        tests.append((name, why))
    if not tests:
        problems.append("見えるテストが 0 件")
    if done is None:
        problems.append("終わりの印（done）がない")
    elif not done:
        problems.append("flutter test が success でない")
    return tests, problems


def to_xml(tests, problems):
    failures = sum(1 for _, w in tests if w) + len(problems)
    out = ['<?xml version="1.0" encoding="UTF-8"?>',
           '<testsuite name="flutter-test" tests=%s failures=%s>' % (quoteattr(str(len(tests) + len(problems))), quoteattr(str(failures)))]
    for name, why in tests:
        if why:
            out.append("  <testcase name=%s><failure message=%s/></testcase>" % (quoteattr(name), quoteattr(why)))
        else:
            out.append("  <testcase name=%s/>" % quoteattr(name))
    for p in problems:
        out.append("  <testcase name=%s><failure message=%s/></testcase>" % (quoteattr("flutter test の全体"), quoteattr(p)))
    out.append("</testsuite>")
    return "\n".join(out) + "\n", failures


def convert(lines):
    tests, problems = parse(lines)
    return to_xml(tests, problems)


def main(argv):
    if len(argv) != 2:
        print("使い方: flutter_junit.py <json> <xml>", file=sys.stderr)
        return 2
    with open(argv[0], encoding="utf-8", errors="replace") as f:
        xml, failures = convert(f.readlines())
    with open(argv[1], "w", encoding="utf-8") as f:
        f.write(xml)
    if failures:
        for line in xml.splitlines():
            if "<failure" in line:
                print("flutter_junit: " + line.strip(), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
