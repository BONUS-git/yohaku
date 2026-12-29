import 'dart:async';
import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/domain/entry.dart';
import 'package:yohaku/domain/local_date.dart';
import 'package:yohaku/ui/entry_screen.dart';
import 'package:yohaku/usecase/save_manual_entry.dart';

import '../support/fake_clock.dart';
import '../support/memory_entry_repository.dart';

/// 保存が終わるまで待つ偽のリポジトリ（保存の途中の 2 回目の押下を確かめる）。
class _GatedRepo extends MemoryEntryRepository {
  final gate = Completer<void>();
  int saves = 0;

  @override
  Future<int> save(NewEntry e) async {
    saves++;
    await gate.future;
    return super.save(e);
  }
}

/// 保存が例外になる偽のリポジトリ。
class _FailingRepo extends MemoryEntryRepository {
  @override
  Future<int> save(NewEntry e) async => throw StateError('壊れた');
}

/// 保存の回数を数える偽のリポジトリ（確かめを通らない書き込みがないことを見る）。
class _CountingRepo extends MemoryEntryRepository {
  int saves = 0;

  @override
  Future<int> save(NewEntry e) {
    saves++;
    return super.save(e);
  }
}

// 手入力の画面（ネットワークなし）。今日は FakeClock の 2026-12-15。値はテスト用の偽の値。
void main() {
  late FakeClock clock;
  late ValueNotifier<bool?> result;

  setUp(() {
    clock = FakeClock(testToday);
    result = ValueNotifier<bool?>(null);
  });

  /// 「開く」を押すと [openManualEntry] で画面を開く台。
  Widget host(SaveManualEntry save, {LocalDate? date}) => WidgetsApp(
        color: const Color(0xFF7F031A),
        debugShowCheckedModeBanner: false,
        pageRouteBuilder: <T>(settings, builder) =>
            PageRouteBuilder<T>(settings: settings, pageBuilder: (c, a, s) => builder(c)),
        home: Builder(
          builder: (context) => Center(
            child: GestureDetector(
              onTap: () async => result.value = await openManualEntry(context, save, date: date),
              child: const Text('開く', textDirection: TextDirection.ltr),
            ),
          ),
        ),
      );

  Future<void> open(WidgetTester tester, MemoryEntryRepository repo, {LocalDate? date}) async {
    tester.view.physicalSize = const Size(480, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(SaveManualEntry(repo, clock), date: date));
    await tester.tap(find.text('開く'));
    await tester.pump();
    await tester.pump();
  }

  Finder input(String id) =>
      find.descendant(of: find.bySemanticsIdentifier(id), matching: find.byType(EditableText));
  String valueOf(WidgetTester tester, String id) => tester.widget<EditableText>(input(id)).controller.text;

  bool selected(WidgetTester tester, String id) =>
      tester.getSemantics(find.bySemanticsIdentifier(id)).flagsCollection.isSelected == Tristate.isTrue;

  Future<void> type(WidgetTester tester, String id, String text) async {
    await tester.enterText(input(id), text);
    await tester.pump();
  }

  Future<void> tapId(WidgetTester tester, String id) async {
    await tester.tap(find.bySemanticsIdentifier(id));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('TC-011 日付を選ばずに始めると日付の欄が今日で、保存した行も今日', (tester) async {
    final handle = tester.ensureSemantics();
    final repo = MemoryEntryRepository();
    await open(tester, repo);

    expect(valueOf(tester, 'date-input'), '2026-12-15');
    expect(find.text('（火）'), findsOneWidget);
    await type(tester, 'amount-input', '700');
    await tapId(tester, 'save-entry');

    expect(repo.rows.single.date, LocalDate(2026, 12, 15));
    handle.dispose();
  });

  testWidgets('TC-019 金額 1280 だけで保存すると 1 行（支出・今日・manual）ができて閉じる', (tester) async {
    final handle = tester.ensureSemantics();
    final repo = MemoryEntryRepository();
    await open(tester, repo);

    await type(tester, 'amount-input', '1280');
    await tapId(tester, 'save-entry');

    expect(repo.rows, hasLength(1));
    final row = repo.rows.single;
    expect(row.amountYen, 1280);
    expect(row.kind, EntryKind.expense);
    expect(row.date, LocalDate(2026, 12, 15));
    expect(row.source, EntrySource.manual);
    expect(find.bySemanticsIdentifier('entry-screen'), findsNothing);
    expect(result.value, isTrue);
    handle.dispose();
  });

  testWidgets('TC-020 日付を渡して始めると日付の欄がその日で、保存した行もその日（one_off）', (tester) async {
    final handle = tester.ensureSemantics();
    final repo = MemoryEntryRepository();
    await open(tester, repo, date: LocalDate(2026, 12, 20));

    expect(valueOf(tester, 'date-input'), '2026-12-20');
    expect(find.text('（日）'), findsOneWidget);
    await type(tester, 'amount-input', '3000');
    await tapId(tester, 'save-entry');

    expect(repo.rows.single.date, LocalDate(2026, 12, 20));
    expect(repo.rows.single.source, EntrySource.oneOff);
    handle.dispose();
  });

  testWidgets('TC-139 目印がそろい、既定の種別は支出', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, MemoryEntryRepository());

    for (final id in [
      'entry-screen',
      'entry-close',
      'amount-input',
      'kind-expense',
      'kind-income',
      'date-input',
      'payee-input',
      'memo-input',
      'save-entry',
    ]) {
      expect(find.bySemanticsIdentifier(id), findsOneWidget, reason: id);
    }
    expect(selected(tester, 'kind-expense'), isTrue);
    expect(selected(tester, 'kind-income'), isFalse);
    expect(find.text('例: 駐輪場'), findsOneWidget);
    expect(find.bySemanticsIdentifier('amount-error'), findsNothing);
    handle.dispose();
  });

  testWidgets('TC-139 外れた値ではリポジトリの保存が 0 回で理由が出て、直すと 1 回になる', (tester) async {
    final handle = tester.ensureSemantics();
    final repo = _CountingRepo();
    await open(tester, repo);

    await tapId(tester, 'save-entry'); // 金額なし
    expect(repo.saves, 0);
    expect(find.bySemanticsIdentifier('amount-error'), findsOneWidget);

    await type(tester, 'amount-input', '12a');
    await type(tester, 'date-input', '2026-02-30');
    await type(tester, 'payee-input', 'p' * 101);
    await type(tester, 'memo-input', 'm' * 1001);
    await tapId(tester, 'save-entry');
    expect(repo.saves, 0);
    for (final id in ['amount-error', 'date-error', 'payee-error', 'memo-error']) {
      expect(find.bySemanticsIdentifier(id), findsOneWidget, reason: id);
    }
    // 理由に入力の値を出さない（入力欄の中身は Text ではない）
    expect(find.byWidgetPredicate((w) => w is Text && (w.data ?? '').contains('12a')), findsNothing);

    await type(tester, 'amount-input', '1280');
    await type(tester, 'date-input', '2026-12-15');
    await type(tester, 'payee-input', '駐輪場');
    await type(tester, 'memo-input', '');
    await tapId(tester, 'save-entry');
    expect(repo.saves, 1);
    expect(repo.rows.single.payee, '駐輪場');
    handle.dispose();
  });

  testWidgets('TC-139 収入を選んで保存すると income', (tester) async {
    final handle = tester.ensureSemantics();
    final repo = MemoryEntryRepository();
    await open(tester, repo);

    await tapId(tester, 'kind-income');
    expect(selected(tester, 'kind-income'), isTrue);
    await type(tester, 'amount-input', '50000');
    await tapId(tester, 'save-entry');

    expect(repo.rows.single.kind, EntryKind.income);
    handle.dispose();
  });

  testWidgets('TC-139 保存の途中に「保存」をもう一度押しても 1 件', (tester) async {
    final handle = tester.ensureSemantics();
    final repo = _GatedRepo();
    await open(tester, repo);

    await type(tester, 'amount-input', '900');
    await tester.tap(find.bySemanticsIdentifier('save-entry'));
    await tester.pump();
    await tester.tap(find.bySemanticsIdentifier('save-entry'));
    await tester.pump();
    repo.gate.complete();
    await tester.pump();
    await tester.pump();

    expect(repo.saves, 1);
    expect(repo.rows, hasLength(1));
    handle.dispose();
  });

  testWidgets('TC-139 「閉じる」では行ができず false を返す', (tester) async {
    final handle = tester.ensureSemantics();
    final repo = MemoryEntryRepository();
    await open(tester, repo);

    await type(tester, 'amount-input', '900');
    await tapId(tester, 'entry-close');

    expect(repo.rows, isEmpty);
    expect(find.bySemanticsIdentifier('entry-screen'), findsNothing);
    expect(result.value, isFalse);
    handle.dispose();
  });

  testWidgets('TC-139 保存が例外なら「保存できませんでした。」を出し、画面は残る', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, _FailingRepo());

    await type(tester, 'amount-input', '900');
    await tapId(tester, 'save-entry');

    expect(find.bySemanticsIdentifier('entry-save-failed'), findsOneWidget);
    expect(find.textContaining('保存できませんでした。'), findsOneWidget);
    expect(find.bySemanticsIdentifier('entry-screen'), findsOneWidget);
    handle.dispose();
  });

  test('TC-139 画面のコードは保存の操作だけを使い、リポジトリや DB を直に触らない', () {
    final src = File('lib/ui/entry_screen.dart').readAsStringSync();
    for (final word in ['EntryRepository', 'data/', 'drift']) {
      expect(src.contains(word), isFalse, reason: word);
    }
    expect(src.contains('checkManualEntryForm'), isTrue); // 保存の前の確かめを通す
  });
}
