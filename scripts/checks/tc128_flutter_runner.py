#!/usr/bin/env python3
"""TC-128: flutter test の走らせ方（scripts/flutter_junit.py）の点検（YOH-080。部品の確かめ。FR は確かめない）。

失敗・エラー・skip・TC の番号がないテスト・0 件・終わりの印がない・success でない、のどれも「通った」と数えず、
JUnit XML に直せることを、偽の JSON の出力で確かめる。標準ライブラリだけ・ネットワークなし。
使い方: python3 -B scripts/checks/tc128_flutter_runner.py
"""
import json
import os
import sys
import xml.etree.ElementTree as ET

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
sys.dont_write_bytecode = True
import flutter_junit  # noqa: E402
import junit_write  # noqa: E402


def ev(**kw):
    return json.dumps(kw)


def stream(tests, done=True, loading=True):
    """tests: (id, name, result, skipped) の一覧から JSON の行を作る"""
    out = []
    if loading:
        out.append(ev(type="testStart", test={"id": 0, "name": "loading /x/test/a_test.dart"}))
        out.append(ev(type="testDone", testID=0, result="success", skipped=False, hidden=True))
    for tid, name, result, skipped in tests:
        out.append(ev(type="testStart", test={"id": tid, "name": name}))
        if result != "success":
            out.append(ev(type="error", testID=tid, error="boom", stackTrace=""))
        out.append(ev(type="testDone", testID=tid, result=result, skipped=skipped, hidden=False))
    if done is not None:
        out.append(ev(type="done", success=done))
    return out


GOOD = [(1, "TC-043 a", "success", False), (2, "group TC-132 b", "success", False)]
BAD = [
    ("失敗", stream([(1, "TC-043 a", "failure", False)])),
    ("エラー", stream([(1, "TC-043 a", "error", False)])),
    ("skip", stream([(1, "TC-043 a", "success", True)])),
    ("TC の番号がない", stream([(1, "番号なし", "success", False)])),
    ("0 件", stream([])),
    ("終わりの印がない", stream(GOOD, done=None)),
    ("success でない", stream(GOOD, done=False)),
    ("読み込みの失敗", [ev(type="testStart", test={"id": 0, "name": "loading /x/a_test.dart"}),
                   ev(type="error", testID=0, error="compile", stackTrace=""),
                   ev(type="testDone", testID=0, result="error", skipped=False, hidden=True),
                   ev(type="done", success=False)]),
    ("終わっていないテスト", [ev(type="testStart", test={"id": 1, "name": "TC-043 a"}), ev(type="done", success=True)]),
]


def main():
    xml, failures = flutter_junit.convert(stream(GOOD))
    if failures:
        print("TC-128: 正しい出力が落ちた", file=sys.stderr)
        return 1
    root = ET.fromstring(xml)
    if root.get("tests") != "2" or root.get("failures") != "0" or len(root.findall("testcase")) != 2:
        print("TC-128: JUnit XML の件数が違う", file=sys.stderr)
        return 1
    # 隠れた読み込みのテストは数えず、ノイズの行は読み飛ばす
    xml, failures = flutter_junit.convert(["not json\n", "{broken"] + stream(GOOD))
    if failures:
        print("TC-128: ノイズの行で落ちた", file=sys.stderr)
        return 1
    for label, lines in BAD:
        xml, failures = flutter_junit.convert(lines)
        if not failures:
            print("TC-128: 偽物が通った: %s" % label, file=sys.stderr)
            return 1
        ET.fromstring(xml)  # 失敗でも読める XML
    print("TC-128: ok")
    return 0


if __name__ == "__main__":
    rc = main()
    junit_write.write("tc128", "TC-128 flutter test の走らせ方", [] if rc == 0 else ["TC-128 の点検が落ちた（標準エラーを見る）"])
    sys.exit(rc)
