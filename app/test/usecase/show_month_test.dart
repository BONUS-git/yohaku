import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/data/app_database.dart';
import 'package:yohaku/data/drift_entry_repository.dart';
import 'package:yohaku/data/drift_settings_repository.dart';
import 'package:yohaku/domain/entry.dart';
import 'package:yohaku/domain/local_date.dart';
import 'package:yohaku/usecase/save_manual_entry.dart';
import 'package:yohaku/usecase/show_month.dart';

import '../support/fake_clock.dart';

// 月を出す操作とメモリ上の DB の結合（ネットワークなし）。今日は FakeClock。値はテスト用の偽の値。
void main() {
  late AppDatabase db;
  late DriftEntryRepository repo;
  late FakeClock clock;
  late SaveManualEntry save;
  late ShowMonth show;

  setUp(() {
    db = AppDatabase.memory();
    repo = DriftEntryRepository(db, now: () => DateTime.utc(2026, 12, 15, 3, 4, 5));
    clock = FakeClock(testToday);
    save = SaveManualEntry(repo, clock);
    show = ShowMonth(repo, clock, DriftSettingsRepository(db));
  });

  tearDown(() => db.close());

  Future<List<Map<String, Object?>>> allRows() async =>
      (await db.customSelect('SELECT * FROM entries ORDER BY id').get()).map((r) => r.data).toList();

  test('TC-141 設定の表がない古い DB でも、月は日曜始まりで出る', () async {
    await db.customStatement('DROP TABLE settings');
    final view = await show(2026, 12);
    expect(view.weekStart.value, 'sunday');
    expect(view.weeks.first.first.weekday, DateTime.sunday);
  });

  test('TC-014 明日以後の日付は予定で出て、今日が進むと確認なしに実績になり、列は書き換わらない', () async {
    final d16 = LocalDate(2026, 12, 16);
    await save(amount: '5000', date: d16);
    final before = await allRows();

    var view = await show(2026, 12);
    expect(view.totals.days[d16]!.state, EntryState.planned);
    expect(view.summary.plannedExpense, 5000);
    expect(view.summary.actualExpense, 0);

    clock.set(LocalDate(2026, 12, 17));
    view = await show(2026, 12);
    expect(view.totals.days[d16]!.state, EntryState.actual);
    expect(view.summary.actualExpense, 5000);
    expect(view.summary.plannedExpense, 0);

    expect(await allRows(), before); // updated_at を含むすべての列が同じ
  });

  test('TC-023 日ごとの支出合計と収入が分かれ、15 日は実績・20 日は予定', () async {
    final d15 = LocalDate(2026, 12, 15);
    final d20 = LocalDate(2026, 12, 20);
    await save(amount: '1200', date: d15);
    await save(amount: '800', date: d15);
    await save(amount: '50000', date: d15, kind: EntryKind.income);
    await save(amount: '3000', date: d20);

    final view = await show(2026, 12);
    final a = view.totals.days[d15]!;
    expect(a.expense, 2000);
    expect(a.income, 50000);
    expect(a.state, EntryState.actual);
    final b = view.totals.days[d20]!;
    expect(b.expense, 3000);
    expect(b.state, EntryState.planned);
    expect(view.weeks.length, 5);
  });

  test('TC-137 inMonth は月の端の日を含み、前後の月を含まない', () async {
    await save(amount: '1', date: LocalDate(2026, 11, 30));
    await save(amount: '2', date: LocalDate(2026, 12, 1));
    await save(amount: '3', date: LocalDate(2026, 12, 31));
    await save(amount: '4', date: LocalDate(2027, 1, 1));
    final rows = await repo.inMonth(2026, 12);
    expect(rows.map((e) => e.amountYen), [2, 3]);
  });
}
