"""scripts/checks/ の点検が結果を JUnit XML（test-results/）に書くための部品（YOH-080）。標準ライブラリだけ。

使い方: import junit_write; junit_write.write("tc130", "TC-130 署名の鍵がない", errors)
errors が空なら成功の 1 件、あれば失敗の 1 件。test-results/ は作業場所の直下（このファイルの 1 つ上）。
"""
import os
from xml.sax.saxutils import escape, quoteattr

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")


def write(name, case, errors, out_dir=None):
    out_dir = out_dir or os.path.join(ROOT, "test-results")
    os.makedirs(out_dir, exist_ok=True)
    fail = len(errors) > 0
    lines = ['<?xml version="1.0" encoding="UTF-8"?>',
             '<testsuite name=%s tests="1" failures="%d">' % (quoteattr(name), 1 if fail else 0),
             '  <testcase classname=%s name=%s>' % (quoteattr(name), quoteattr(case))]
    if fail:
        lines.append("    <failure message=%s>%s</failure>" % (quoteattr(str(errors[0])[:200]), escape("\n".join(map(str, errors)))))
    lines += ["  </testcase>", "</testsuite>", ""]
    with open(os.path.join(out_dir, name + ".xml"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
