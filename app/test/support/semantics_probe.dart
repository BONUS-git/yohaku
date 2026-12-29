import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// 画面のテスト用: 意味の木（Semantics）をたどって、目印・ラベル・文字を集める。
/// 呼ぶ前に `tester.ensureSemantics()` を済ませる。
Iterable<SemanticsNode> semanticsNodes(WidgetTester tester) {
  final out = <SemanticsNode>[];
  void visit(SemanticsNode n) {
    out.add(n);
    n.visitChildren((c) {
      visit(c);
      return true;
    });
  }

  // 根は `app-root`（`main.dart` が付ける）。ここから下の意味の木をたどる
  visit(tester.getSemantics(find.bySemanticsIdentifier('app-root')));
  return out;
}

/// 画面にある `identifier` のすべて。
Set<String> semanticsIdentifiers(WidgetTester tester) =>
    {for (final n in semanticsNodes(tester)) if (n.identifier.isNotEmpty) n.identifier};

/// 画面の文字（`Text` の中身）と読み上げのラベル・値・ヒント。見えていない（オフステージの）部品は含めない。
List<String> screenTexts(WidgetTester tester) => [
      for (final w in tester.widgetList<RichText>(find.byType(RichText))) w.text.toPlainText(),
      for (final n in semanticsNodes(tester)) ...[n.label, n.value, n.hint],
    ].where((s) => s.isNotEmpty).toList();
