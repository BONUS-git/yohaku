import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/domain/entry.dart';
import 'package:yohaku/domain/local_date.dart';
import 'package:yohaku/main.dart';
import 'package:yohaku/usecase/save_manual_entry.dart';
import 'package:yohaku/usecase/show_month.dart';

import '../support/fake_clock.dart';
import '../support/memory_entry_repository.dart';

const _hint = '「撮って記録」と「手で入れる」で記録できます。';

// 月表示の画面（ネットワークなし）。今日は FakeClock の 2026-12-15。値はテスト用の偽の値。
void main() {
  late MemoryEntryRepository repo;
  late FakeClock clock;

  setUp(() {
    repo = MemoryEntryRepository();
    clock = FakeClock(testToday);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(480, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(YohakuApp(
      showMonth: ShowMonth(repo, clock),
      saveManualEntry: SaveManualEntry(repo, clock),
    ));
    await tester.pump();
  }

  Future<void> add(String date, int yen, {EntryKind kind = EntryKind.expense}) => repo.save(NewEntry(
        amountYen: yen,
        kind: kind,
        date: LocalDate.parse(date),
        source: EntrySource.manual,
      ));

  testWidgets('TC-136 空の月: 7 列・5 週・金額なし・サマリーは 0円・案内は 1 行だけ・権限も絵もない', (tester) async {
    final channels = <String>[];
    tester.binding.defaultBinaryMessenger.allMessagesHandler = (channel, handler, message) async {
      channels.add(channel);
      return handler?.call(message);
    };
    addTearDown(() => tester.binding.defaultBinaryMessenger.allMessagesHandler = null);

    await pumpApp(tester);

    expect(find.text('2026年12月'), findsOneWidget);
    for (final l in ['日', '月', '火', '水', '木', '金', '土']) {
      expect(find.text(l), findsOneWidget);
    }
    // 日の数字のマスは 5 週 × 7 日
    final dayNumbers = find.byWidgetPredicate((w) => w is Text && RegExp(r'^\d{1,2}$').hasMatch(w.data ?? ''));
    expect(dayNumbers, findsNWidgets(35));
    // 金額のマスがない（3 けた以上の数・「+」の数がない。凡例の見本 1,000 は除く）
    bool isAmount(Widget w) =>
        w is Text && RegExp(r'^\+?\d[\d,]{2,}$').hasMatch(w.data ?? '') && w.data != '1,000' && w.data != '+1,000';
    expect(find.byWidgetPredicate(isAmount), findsNothing);

    expect(find.text('0円', findRichText: true), findsNWidgets(3));

    expect(find.text(_hint), findsOneWidget);
    expect(tester.widget<Text>(find.text(_hint)).style!.color, const Color(0xFF5E5A53));

    expect(find.byType(Image), findsNothing);
    // 重なった画面（ダイアログなど）がない。Navigator の画面は透明の ModalBarrier を持つので、barrier ではなく経路で見る
    expect(tester.state<NavigatorState>(find.byType(Navigator)).canPop(), isFalse);
    expect(channels.where((c) => !c.startsWith('flutter/')), isEmpty); // 権限などの呼び出しがない
  });

  testWidgets('TC-137 identifier がそろい、月を切り替えられ、前面に戻ると予定が実績に変わる', (tester) async {
    final handle = tester.ensureSemantics();
    await add('2026-12-16', 5000);
    await pumpApp(tester);

    for (final id in [
      'app-root',
      'month-screen',
      'month-title',
      'month-prev',
      'month-next',
      'month-grid',
      'month-legend',
      'month-summary',
      'month-summary-actual-expense',
      'month-summary-planned-expense',
      'month-summary-planned-income',
      'month-manual-entry',
      'day-2026-12-01',
      'day-2026-12-31',
    ]) {
      expect(find.bySemanticsIdentifier(id), findsOneWidget, reason: id);
    }
    expect(find.bySemanticsIdentifier('month-empty-hint'), findsNothing); // 金額のある月には出さない
    expect(find.bySemanticsIdentifier('day-2026-11-29'), findsNothing); // 月の外のマスは持たない

    String label(String id) => tester.getSemantics(find.bySemanticsIdentifier(id)).label;
    expect(label('day-2026-12-15'), contains('今日'));
    expect(label('day-2026-12-16'), contains('予定'));
    expect(label('month-summary-planned-expense'), contains('5,000'));

    await tester.tap(find.bySemanticsIdentifier('month-next'));
    await tester.pump();
    expect(find.text('2027年1月'), findsOneWidget);
    await tester.tap(find.bySemanticsIdentifier('month-prev'));
    await tester.pump();
    await tester.tap(find.bySemanticsIdentifier('month-prev'));
    await tester.pump();
    expect(find.text('2026年11月'), findsOneWidget);
    await tester.tap(find.bySemanticsIdentifier('month-next'));
    await tester.pump();
    expect(find.text('2026年12月'), findsOneWidget);

    clock.set(LocalDate(2026, 12, 17));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(label('day-2026-12-16'), contains('実績'));
    expect(label('day-2026-12-16'), isNot(contains('予定')));
    expect(label('day-2026-12-17'), contains('今日'));
    handle.dispose();
  });

  testWidgets('TC-137 今月以外の月のサマリーは、その月の値を「N月の」の見出しで出す', (tester) async {
    final handle = tester.ensureSemantics();
    await add('2026-12-10', 1000); // 今月の実績
    await add('2026-11-20', 4000); // 過去の月: 全額が実績
    await add('2027-01-05', 7000); // 先の月: 全額が予定
    await add('2027-01-06', 30000, kind: EntryKind.income);
    await pumpApp(tester);

    String label(String id) => tester.getSemantics(find.bySemanticsIdentifier(id)).label;
    expect(label('month-summary-actual-expense'), '今月の支出（実績） 1,000円');

    await tester.tap(find.bySemanticsIdentifier('month-prev'));
    await tester.pump();
    await tester.pump();
    expect(label('month-summary-actual-expense'), '11月の支出（実績） 4,000円');
    expect(label('month-summary-planned-expense'), '11月の予定支出 0円');
    expect(label('month-summary-planned-income'), '11月の予定収入 0円');

    await tester.tap(find.bySemanticsIdentifier('month-next'));
    await tester.pump();
    await tester.tap(find.bySemanticsIdentifier('month-next'));
    await tester.pump();
    await tester.pump();
    expect(label('month-summary-actual-expense'), '1月の支出（実績） 0円');
    expect(label('month-summary-planned-expense'), '1月の予定支出 7,000円');
    expect(label('month-summary-planned-income'), '1月の予定収入 +30,000円');
    handle.dispose();
  });

  testWidgets('TC-011 月表示の「手で入れる」から開くと日付が今日で、保存すると月表示に出る', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    expect(find.bySemanticsIdentifier('day-2026-12-15'), findsOneWidget);
    String label(String id) => tester.getSemantics(find.bySemanticsIdentifier(id)).label;
    expect(label('day-2026-12-15'), isNot(contains('円')));

    await tester.tap(find.bySemanticsIdentifier('month-manual-entry'));
    await tester.pump();
    await tester.pump();
    expect(find.bySemanticsIdentifier('entry-screen'), findsOneWidget);
    Finder input(String id) =>
        find.descendant(of: find.bySemanticsIdentifier(id), matching: find.byType(EditableText));
    expect(tester.widget<EditableText>(input('date-input')).controller.text, '2026-12-15');

    await tester.enterText(input('amount-input'), '1280');
    await tester.pump();
    await tester.tap(find.bySemanticsIdentifier('save-entry'));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.bySemanticsIdentifier('entry-screen'), findsNothing);
    expect(repo.rows.single.date, testToday);
    expect(label('day-2026-12-15'), contains('1,280円'));
    handle.dispose();
  });

  testWidgets('TC-137 横のスワイプでも前後の月に移る', (tester) async {
    await pumpApp(tester);
    await tester.fling(find.text('日'), const Offset(-300, 0), 1000);
    await tester.pump();
    expect(find.text('2027年1月'), findsOneWidget);
  });
}
