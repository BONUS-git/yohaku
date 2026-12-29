import 'package:flutter/widgets.dart';

import '../domain/entry.dart';
import 'dashed_border.dart';
import 'palette.dart';
import 'yen_format.dart';

/// 一覧に出す名前。利用先が空なら種別（「支出」「収入」）。
String entryTitle(Entry e) {
  final p = e.payee;
  if (p != null && p.isNotEmpty) return p;
  return e.kind == EntryKind.expense ? '支出' : '収入';
}

/// 補助の行（「支出・手入力」など）。
String entrySub(Entry e) {
  final kind = e.kind == EntryKind.expense ? '支出' : '収入';
  final source = switch (e.source) {
    EntrySource.manual => '手入力',
    EntrySource.oneOff => '単発の予定',
    EntrySource.image => '画像取り込み',
    EntrySource.recurring => '定期項目',
  };
  return '$kind・$source';
}

/// 日の詳細・今日の一覧の 1 行（モック `day.html` の `.list li`）。押すと編集の画面を開く。
/// 押せる大きさは 44px 以上。読み上げのラベルに状態と発生元を入れる。
class EntryRow extends StatelessWidget {
  const EntryRow({super.key, required this.identifier, required this.entry, required this.planned, required this.onTap});

  final String identifier;
  final Entry entry;
  final bool planned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final income = entry.kind == EntryKind.income;
    final amount = '${cellAmount(entry.amountYen, income: income)}円';
    final color = income ? Palette.income : (planned ? Palette.muted : Palette.ink);
    final label = '${entryTitle(entry)}、${planned ? '予定' : '実績'}、${entrySub(entry)}、$amount';
    return Semantics(
      identifier: identifier,
      label: label,
      button: true,
      container: true,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Palette.rule))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text.rich(TextSpan(children: [
                  if (planned)
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: DashedBorder(
                          color: Palette.muted,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4),
                            child: Text('予定', style: TextStyle(fontSize: 11, color: Palette.muted, height: 1.5)),
                          ),
                        ),
                      ),
                    ),
                  TextSpan(text: entryTitle(entry)),
                ])),
                Text(entrySub(entry), style: const TextStyle(fontSize: 13, color: Palette.muted, height: 1.6)),
              ]),
            ),
            const SizedBox(width: 12),
            Text(amount,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(color: color, fontWeight: planned ? FontWeight.w400 : FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}
