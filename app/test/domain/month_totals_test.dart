import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/domain/entry.dart';
import 'package:yohaku/domain/local_date.dart';
import 'package:yohaku/domain/month_grid.dart';
import 'package:yohaku/domain/month_totals.dart';

Entry _e(int id, String date, int yen, {EntryKind kind = EntryKind.expense, bool skipped = false}) => Entry(
      id: id,
      amountYen: yen,
      kind: kind,
      date: LocalDate.parse(date),
      payee: null,
      memo: null,
      source: EntrySource.manual,
      imagePath: null,
      importKey: null,
      recurringId: null,
      skipped: skipped,
      createdAt: 't',
      updatedAt: 't',
    );

// 値はすべてテスト用の偽の値。
void main() {
  test('TC-030 月のサマリー: 今日 2026-12-15 の境目で 3 つの値だけが出る', () {
    final today = LocalDate(2026, 12, 15);
    final totals = totalMonth([
      _e(1, '2026-12-01', 1000),
      _e(2, '2026-12-15', 2000),
      _e(3, '2026-12-16', 3000),
      _e(4, '2026-12-31', 4000),
      _e(5, '2026-12-10', 200000, kind: EntryKind.income),
      _e(6, '2026-12-25', 300000, kind: EntryKind.income),
      _e(7, '2026-11-30', 500),
      _e(8, '2027-01-01', 600),
    ], 2026, 12, today);
    expect(totals.summary.actualExpense, 3000);
    expect(totals.summary.plannedExpense, 7000);
    expect(totals.summary.plannedIncome, 300000);
  });

  test('TC-030 skipped の行は数えない', () {
    final totals = totalMonth([_e(1, '2026-12-20', 900, skipped: true)], 2026, 12, LocalDate(2026, 12, 15));
    expect(totals.summary.plannedExpense, 0);
    expect(totals.days, isEmpty);
  });

  test('TC-137 月のグリッドは 5 か 6 週 × 7 日で、週の始まりを選べる', () {
    final dec = monthGrid(2026, 12);
    expect(dec.length, 5);
    expect(dec.first.first, LocalDate(2026, 11, 29)); // 日曜始まり
    expect(dec.last.last, LocalDate(2027, 1, 2));
    expect(monthGrid(2026, 8).length, 6); // 8/1 は土曜
    expect(monthGrid(2026, 12, weekStart: DateTime.monday).first.first, LocalDate(2026, 11, 30));
  });
}
