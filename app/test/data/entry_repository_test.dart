import 'package:drift/native.dart' show SqliteException;
import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/data/app_database.dart';
import 'package:yohaku/data/drift_entry_repository.dart';
import 'package:yohaku/data/schema.dart';
import 'package:yohaku/domain/entry.dart';
import 'package:yohaku/domain/entry_state.dart';
import 'package:yohaku/domain/entry_validation.dart';
import 'package:yohaku/domain/local_date.dart';
import 'package:yohaku/usecase/save_manual_entry.dart';

import '../support/fake_clock.dart';

// `EntryRepository` と「手入力で保存する」操作の結合（メモリ上の DB。ネットワークなし）。
// 今日は FakeClock で 2026-12-15 に固定する。値はすべて「テスト用」の偽の値。
void main() {
  late AppDatabase db;
  late DriftEntryRepository repo;
  late SaveManualEntry save;

  setUp(() {
    db = AppDatabase.memory();
    repo = DriftEntryRepository(db, now: () => DateTime.utc(2026, 12, 15, 3, 4, 5));
    save = SaveManualEntry(repo, FakeClock(testToday));
  });

  tearDown(() => db.close());

  Future<int> count() async {
    final rows = await db.customSelect('SELECT COUNT(*) AS c FROM entries').get();
    return rows.single.data['c']! as int;
  }

  // 検査用に、値を直に入れる（入力の確かめを通らない経路）。CHECK で断られることを見る。
  Future<void> rawInsert({int amount = 100, String kind = 'expense', String source = 'manual'}) {
    return db.customStatement(
      'INSERT INTO entries (amount_yen, kind, date, source, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?)',
      [amount, kind, '2026-12-15', source, 't', 't'],
    );
  }

  Matcher checkFailure() => throwsA(
        isA<SqliteException>().having((e) => e.message, 'message', contains('CHECK constraint failed')),
      );

  test('TC-007 手入力で保存したエントリを読み戻すと 8 項目がそろう。状態は日付から求め、画像は空', () async {
    final r = await save(
      amount: '1234',
      date: LocalDate(2026, 12, 15),
      kind: EntryKind.expense,
      payee: 'テスト用 店',
      memo: 'テスト用 メモ',
    );
    expect(r, isA<ManualEntrySaved>());

    final entries = await repo.onDay(LocalDate(2026, 12, 15));
    expect(entries, hasLength(1));
    final e = entries.single;
    expect(e.amountYen, 1234);
    expect(e.kind, EntryKind.expense);
    expect(e.date, LocalDate(2026, 12, 15));
    expect(e.payee, 'テスト用 店');
    expect(e.memo, 'テスト用 メモ');
    expect(e.source, EntrySource.manual);
    expect(e.imagePath, isNull);
    expect(entryStateOf(e.date, testToday), EntryState.actual);
    expect(e.createdAt, '2026-12-15T03:04:05.000Z');

    await save(amount: '500', date: LocalDate(2026, 12, 16));
    final next = (await repo.onDay(LocalDate(2026, 12, 16))).single;
    expect(entryStateOf(next.date, testToday), EntryState.planned);
  });

  test('TC-009 金額が空のまま手入力を保存すると保存されず、行の数が変わらない', () async {
    final before = await count();
    final r = await save(amount: '', date: testToday);
    expect(r, isA<ManualEntryRejected>());
    expect((r as ManualEntryRejected).errors.single.problem, InputProblem.amountMissing);
    expect(await count(), before);
  });

  test('TC-009 amount_yen = 0 の行を直に入れると CHECK で断られる（ADR 0001）', () async {
    await expectLater(rawInsert(amount: 0), checkFailure());
    await expectLater(rawInsert(amount: 10000000000), checkFailure());
    expect(await count(), 0);
  });

  test('TC-010 種別の支出・収入は kind が expense・income になり、ほかの値は CHECK で断られる', () async {
    await save(amount: '100', date: testToday, kind: EntryKind.expense);
    await save(amount: '200', date: testToday, kind: EntryKind.income);
    final rows = await db.customSelect('SELECT amount_yen, kind FROM entries ORDER BY id').get();
    expect(rows.map((r) => r.data['kind']), ['expense', 'income']);
    await expectLater(rawInsert(kind: 'refund'), checkFailure());
    expect(await count(), 2);
  });

  test('TC-016 今日以前は manual、明日以後は one_off。ほかの source は CHECK で断られる', () async {
    final today = await save(amount: '100', date: testToday);
    final past = await save(amount: '100', date: LocalDate(2026, 1, 1));
    final tomorrow = await save(amount: '100', date: LocalDate(2026, 12, 16));
    final far = await save(amount: '100', date: LocalDate(2027, 1, 1));
    expect((today as ManualEntrySaved).source, EntrySource.manual);
    expect((past as ManualEntrySaved).source, EntrySource.manual);
    expect((tomorrow as ManualEntrySaved).source, EntrySource.oneOff);
    expect((far as ManualEntrySaved).source, EntrySource.oneOff);

    final rows = await db.customSelect('SELECT date, source FROM entries ORDER BY id').get();
    expect(rows.map((r) => r.data['source']), ['manual', 'manual', 'one_off', 'one_off']);

    for (final ok in ['image', 'manual', 'one_off']) {
      await rawInsert(source: ok);
    }
    await expectLater(rawInsert(source: 'bogus'), checkFailure());
    // skipped と recurring_id は source = 'recurring' の行だけ（db.md の CHECK）
    await expectLater(
      db.customStatement(
        "INSERT INTO entries (amount_yen, kind, date, source, skipped, created_at, updated_at) "
        "VALUES (1, 'expense', '2026-12-15', 'manual', 1, 't', 't')",
      ),
      checkFailure(),
    );
  });

  test('TC-017 entries の列は db.md の 13 列だけで、状態・カテゴリ・費目・予算・評価の列がない', () async {
    final rows = await db.customSelect('PRAGMA table_info(entries)').get();
    final names = rows.map((r) => r.data['name']! as String).toList();
    expect(names, entriesColumns);
    expect(names, hasLength(13));
    for (final banned in ['state', 'status', 'category', 'expense_item', 'budget', 'rating']) {
      expect(names, isNot(contains(banned)));
    }
  });

  test('TC-018 引用符と ; と DROP TABLE を含む利用先も同じ文字列で読み戻せ、表が壊れない。空は NULL', () async {
    const nasty = "テスト'; DROP TABLE entries; --\"😀";
    await save(amount: '100', date: testToday, payee: nasty, memo: nasty);
    await save(amount: '200', date: testToday);

    final entries = await repo.onDay(testToday);
    expect(entries, hasLength(2));
    expect(entries[0].payee, nasty);
    expect(entries[0].memo, nasty);
    expect(entries[1].payee, isNull);
    expect(entries[1].memo, isNull);

    final tables = await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'entries'").get();
    expect(tables, hasLength(1));
    expect(await count(), 2);
  });

  test('TC-022 外れた値（金額 10,000,000,000・利用先 101 字・メモ 1,001 字）は欄と理由が返り、行の数が変わらない', () async {
    final r = await save(
      amount: '10000000000',
      date: testToday,
      payee: 'あ' * 101,
      memo: 'あ' * 1001,
    );
    expect(r, isA<ManualEntryRejected>());
    expect((r as ManualEntryRejected).errors, [
      const InputError(EntryField.amount, InputProblem.amountTooLarge),
      const InputError(EntryField.payee, InputProblem.payeeTooLong),
      const InputError(EntryField.memo, InputProblem.memoTooLong),
    ]);
    expect(await count(), 0);

    // 境目の値は保存できる（TC-021 と対）
    final ok = await save(amount: '9999999999', date: testToday, payee: 'あ' * 100, memo: 'あ' * 1000);
    expect(ok, isA<ManualEntrySaved>());
    expect(await count(), 1);
  });

  test('TC-134 保存の途中で失敗したら戻り、行が残らない（1 操作 1 トランザクション）', () async {
    await expectLater(
      repo.transaction(() async {
        await repo.save(NewEntry(
          amountYen: 100,
          kind: EntryKind.expense,
          date: testToday,
          source: EntrySource.manual,
        ));
        throw StateError('途中で止まる');
      }),
      throwsStateError,
    );
    expect(await count(), 0);
    final id = await repo.save(NewEntry(
      amountYen: 100,
      kind: EntryKind.expense,
      date: testToday,
      source: EntrySource.manual,
    ));
    await repo.delete(id);
    expect(await count(), 0);
  });
}
