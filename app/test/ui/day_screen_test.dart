import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/domain/entry.dart';
import 'package:yohaku/domain/local_date.dart';

import '../support/app_harness.dart';
import '../support/fake_clock.dart';
import '../support/memory_entry_repository.dart';

// 日の詳細の画面（ネットワークなし）。今日は FakeClock の 2026-12-15（火）。値はテスト用の偽の値。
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
    await tester.pumpWidget(buildApp(repo, clock));
    await tester.pump();
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump();
    }
  }

  Future<void> tapId(WidgetTester tester, String id) async {
    await tester.tap(find.bySemanticsIdentifier(id));
    await settle(tester);
  }

  Future<int> add(String date, int yen, {String? payee, EntryKind kind = EntryKind.expense}) => repo.save(NewEntry(
        amountYen: yen,
        kind: kind,
        date: LocalDate.parse(date),
        source: EntrySource.manual,
        payee: payee,
      ));

  String label(WidgetTester tester, String id) => tester.getSemantics(find.bySemanticsIdentifier(id)).label;

  Finder input(String id) => find.descendant(of: find.bySemanticsIdentifier(id), matching: find.byType(EditableText));

  Future<void> enter(WidgetTester tester, String id, String text) async {
    await tester.enterText(input(id), text);
    await tester.pump();
  }

  testWidgets('TC-027 日のマスから日の詳細を開き、編集・削除・その日からの追加ができ、月表示に合計が出る', (tester) async {
    final handle = tester.ensureSemantics();
    final id = await add('2026-12-15', 300, payee: 'テスト用 駐輪場');
    await add('2026-12-16', 5000);
    await pumpApp(tester);

    await tapId(tester, 'day-2026-12-15');
    expect(find.bySemanticsIdentifier('day-screen'), findsOneWidget);
    expect(find.text('12月15日（火）'), findsOneWidget);
    expect(find.text('テスト用 駐輪場', findRichText: true), findsOneWidget);
    expect(label(tester, 'entry-$id'), contains('実績'));

    // 編集
    await tapId(tester, 'entry-$id');
    expect(find.bySemanticsIdentifier('entry-screen'), findsOneWidget);
    expect(find.text('記録を直す'), findsOneWidget);
    expect(tester.widget<EditableText>(input('amount-input')).controller.text, '300');
    expect(tester.widget<EditableText>(input('payee-input')).controller.text, 'テスト用 駐輪場');
    await enter(tester, 'amount-input', '450');
    await tapId(tester, 'save-entry');
    expect(find.bySemanticsIdentifier('entry-screen'), findsNothing);
    expect(repo.rows.firstWhere((r) => r.id == id).amountYen, 450);
    expect(repo.rows.firstWhere((r) => r.id == id).source, EntrySource.manual); // 発生元は変わらない
    expect(label(tester, 'entry-$id'), contains('450円'));

    // 削除（その場で確かめてから消す）
    await tapId(tester, 'entry-$id');
    await tapId(tester, 'delete-entry');
    expect(repo.rows.where((r) => r.id == id), isNotEmpty); // 確かめの前は消えていない
    await tapId(tester, 'delete-entry-confirm');
    expect(find.bySemanticsIdentifier('entry-screen'), findsNothing);
    expect(find.bySemanticsIdentifier('day-empty'), findsOneWidget);
    expect(repo.rows.where((r) => r.id == id), isEmpty);
    expect(repo.checkpoints, 1);

    // その日から追加
    await tapId(tester, 'add-entry');
    expect(tester.widget<EditableText>(input('date-input')).controller.text, '2026-12-15');
    await enter(tester, 'amount-input', '700');
    await tapId(tester, 'save-entry');
    expect(find.bySemanticsIdentifier('entry-screen'), findsNothing);
    expect(repo.rows.last.date, testToday);
    expect(repo.rows.last.amountYen, 700);
    expect(find.bySemanticsIdentifier('day-empty'), findsNothing);

    // 月表示に戻ると、マスに合計が出る
    await tapId(tester, 'day-back');
    expect(find.bySemanticsIdentifier('day-screen'), findsNothing);
    expect(label(tester, 'day-2026-12-15'), contains('700円'));
    handle.dispose();
  });

  testWidgets('TC-097 日の詳細の編集で外れた値にすると、欄に理由が出て、update は 0 回で行は変わらない', (tester) async {
    final handle = tester.ensureSemantics();
    final id = await add('2026-12-15', 1234, payee: 'テスト用 店');
    await pumpApp(tester);
    tester.view.physicalSize = const Size(480, 6000); // 1,001 字のメモで欄が縦に伸びても、保存が画面に入る
    await tapId(tester, 'day-2026-12-15');
    await tapId(tester, 'entry-$id');

    await enter(tester, 'amount-input', '10000000000');
    await tapId(tester, 'save-entry');
    expect(find.bySemanticsIdentifier('amount-error'), findsOneWidget);
    expect(find.text('！ 金額は 9,999,999,999 円までです'), findsOneWidget);

    await enter(tester, 'amount-input', '1234');
    await enter(tester, 'payee-input', '${'あ' * 100}👨‍👩‍👧');
    await enter(tester, 'memo-input', 'a' * 1001);
    await tapId(tester, 'save-entry');
    expect(find.bySemanticsIdentifier('amount-error'), findsNothing);
    expect(find.bySemanticsIdentifier('payee-error'), findsOneWidget);
    expect(find.bySemanticsIdentifier('memo-error'), findsOneWidget);

    expect(repo.updates, 0);
    expect(repo.rows.single.amountYen, 1234);
    expect(repo.rows.single.payee, 'テスト用 店');
    expect(find.bySemanticsIdentifier('entry-screen'), findsOneWidget); // 閉じない
    handle.dispose();
  });

  testWidgets('TC-140 日の詳細の目印がそろい、行のない日は案内が 1 行だけ', (tester) async {
    final handle = tester.ensureSemantics();
    final id = await add('2026-12-15', 300);
    await pumpApp(tester);
    await tapId(tester, 'day-2026-12-15');

    for (final k in [
      'app-root',
      'day-screen',
      'day-back',
      'day-prev',
      'day-next',
      'day-title',
      'day-list',
      'entry-$id',
      'add-entry',
    ]) {
      expect(find.bySemanticsIdentifier(k), findsOneWidget, reason: k);
    }
    expect(find.bySemanticsIdentifier('day-empty'), findsNothing);
    expect(find.text('今日。この日の支出 300円'), findsOneWidget);
    expect(find.text('日付が過ぎると、確認の操作なしに実績になります。'), findsOneWidget);

    await tapId(tester, 'day-prev'); // 12-14: 行がない
    expect(find.text('12月14日（月）'), findsOneWidget);
    expect(find.bySemanticsIdentifier('day-empty'), findsOneWidget);
    expect(find.bySemanticsIdentifier('entry-$id'), findsNothing);
    expect(find.text('昨日。この日の支出 0円'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('TC-140 明日の行に「予定」の札が出て、前の日・次の日に移れる', (tester) async {
    final handle = tester.ensureSemantics();
    await add('2026-12-15', 300);
    final planned = await add('2026-12-16', 2500, payee: 'テスト用 習い事');
    await add('2026-12-16', 100000, kind: EntryKind.income);
    await pumpApp(tester);
    await tapId(tester, 'day-2026-12-16');

    expect(find.text('12月16日（水）'), findsOneWidget);
    expect(find.text('予定'), findsNWidgets(2)); // 2 行とも予定の札
    expect(label(tester, 'entry-$planned'), contains('予定'));
    expect(find.text('明日。この日の予定支出 2,500円・収入 +100,000円'), findsOneWidget);

    await tapId(tester, 'day-prev');
    expect(find.text('12月15日（火）'), findsOneWidget);
    expect(find.text('予定'), findsNothing);
    await tapId(tester, 'day-next');
    await tapId(tester, 'day-next');
    expect(find.text('12月17日（木）'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('TC-140 削除の確かめで「やめる」を押すと行が残り、定期の回には削除が出ない', (tester) async {
    final handle = tester.ensureSemantics();
    final id = await add('2026-12-15', 300);
    final rec = repo.addRecurring(
      NewEntry(amountYen: 2500, kind: EntryKind.expense, date: testToday, source: EntrySource.recurring),
      recurringId: 7,
    );
    await pumpApp(tester);
    await tapId(tester, 'day-2026-12-15');

    await tapId(tester, 'entry-$id');
    expect(find.bySemanticsIdentifier('delete-entry'), findsOneWidget);
    expect(find.bySemanticsIdentifier('delete-entry-confirm'), findsNothing);
    await tapId(tester, 'delete-entry');
    expect(find.bySemanticsIdentifier('delete-entry-confirm'), findsOneWidget);
    expect(find.bySemanticsIdentifier('delete-entry-cancel'), findsOneWidget);
    await tapId(tester, 'delete-entry-cancel');
    expect(find.bySemanticsIdentifier('delete-entry-confirm'), findsNothing);
    expect(find.bySemanticsIdentifier('delete-entry'), findsOneWidget);
    expect(repo.deletes, 0);
    expect(repo.checkpoints, 0);
    expect(repo.rows.where((r) => r.id == id), isNotEmpty);

    await tapId(tester, 'entry-close');
    expect(find.bySemanticsIdentifier('entry-$id'), findsOneWidget); // 行が残る

    await tapId(tester, 'entry-$rec');
    expect(find.bySemanticsIdentifier('entry-screen'), findsOneWidget);
    expect(find.bySemanticsIdentifier('delete-entry'), findsNothing); // 定期の回には出さない
    expect(find.bySemanticsIdentifier('save-entry'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('TC-140 月表示の今日の一覧に今日の分が出て、行から編集でき、その中に「手で入れる」がある', (tester) async {
    final handle = tester.ensureSemantics();
    final id = await add('2026-12-15', 300, payee: 'テスト用 駐輪場');
    await add('2026-12-20', 900); // 今日でない日は一覧に出ない
    await pumpApp(tester);

    expect(find.bySemanticsIdentifier('month-today-list'), findsOneWidget);
    expect(find.text('今日 12月15日（火）'), findsOneWidget);
    expect(find.bySemanticsIdentifier('today-entry-$id'), findsOneWidget);
    expect(find.bySemanticsIdentifier('today-entry-2'), findsNothing);
    // 「手で入れる」は今日の一覧の下（凡例の下ではなく、行のあと）
    final listBottom = tester.getBottomLeft(find.bySemanticsIdentifier('today-entry-$id')).dy;
    final manualTop = tester.getTopLeft(find.bySemanticsIdentifier('month-manual-entry')).dy;
    expect(manualTop, greaterThanOrEqualTo(listBottom));

    await tapId(tester, 'today-entry-$id');
    expect(find.bySemanticsIdentifier('entry-screen'), findsOneWidget);
    expect(tester.widget<EditableText>(input('amount-input')).controller.text, '300');
    handle.dispose();
  });

  testWidgets('TC-140 今日の分がないとき、今日の一覧は何も出さず「手で入れる」だけがある', (tester) async {
    final handle = tester.ensureSemantics();
    await add('2026-12-20', 900);
    await pumpApp(tester);
    expect(find.bySemanticsIdentifier('month-today-list'), findsNothing);
    expect(find.bySemanticsIdentifier('month-manual-entry'), findsOneWidget);
    handle.dispose();
  });

  test('TC-140 4 つの画面のソースに、リポジトリや DB の文字列がない', () {
    for (final f in ['day_screen', 'entry_screen', 'month_screen', 'entry_row']) {
      final src = File('lib/ui/$f.dart').readAsStringSync();
      for (final word in ['EntryRepository', "data/", 'drift', 'customSelect', 'AppDatabase']) {
        expect(src.contains(word), isFalse, reason: '$f に $word');
      }
    }
  });
}
