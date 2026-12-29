import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/data/app_database.dart';
import 'package:yohaku/data/drift_entry_repository.dart';
import 'package:yohaku/domain/entry.dart';
import 'package:yohaku/domain/local_date.dart';
import 'package:yohaku/domain/manual_entry_form.dart';
import 'package:yohaku/usecase/save_manual_entry.dart';

import '../support/fake_clock.dart';

// 手入力の画面が通す順（欄の確かめ → 手入力で保存する）を、実際の DB（メモリ上）で確かめる。
// widget は使わない（drift を FakeAsync で動かさないため、画面のテストと分ける）。ネットワークなし。値は偽の値。
void main() {
  late AppDatabase db;
  late SaveManualEntry save;

  setUp(() {
    db = AppDatabase.memory();
    save = SaveManualEntry(DriftEntryRepository(db), FakeClock(testToday));
  });

  tearDown(() => db.close());

  /// 画面と同じ順: 欄の確かめを通したときだけ保存を呼ぶ。保存したら true。
  Future<bool> submit({
    String amount = '',
    LocalDate? from,
    EntryKind kind = EntryKind.expense,
    String payee = '',
    String memo = '',
  }) async {
    final date = initialEntryDate(today: save.today(), from: from).toString();
    final check = checkManualEntryForm(amount: amount, date: date, payee: payee, memo: memo);
    if (!check.isValid) return false;
    final r = await save(amount: amount, date: check.date!, kind: kind, payee: payee, memo: memo);
    return r is ManualEntrySaved;
  }

  Future<List<Map<String, Object?>>> rows() async =>
      (await db.customSelect('SELECT * FROM entries').get()).map((r) => r.data).toList();

  test('TC-011 日付を選ばずに保存すると date は今日', () async {
    expect(await submit(amount: '700'), isTrue);
    expect((await rows()).single['date'], '2026-12-15');
  });

  test('TC-019 金額だけで保存すると、支出・利用先とメモは NULL・manual の 1 行', () async {
    expect(await submit(amount: '1280'), isTrue);
    final r = (await rows()).single;
    expect(r['amount_yen'], 1280);
    expect(r['kind'], 'expense');
    expect(r['date'], '2026-12-15');
    expect(r['payee'], isNull);
    expect(r['memo'], isNull);
    expect(r['source'], 'manual');
  });

  test('TC-020 日付を渡して保存すると date はその日で、先の日なので one_off', () async {
    expect(await submit(amount: '3000', from: LocalDate(2026, 12, 20)), isTrue);
    final r = (await rows()).single;
    expect(r['date'], '2026-12-20');
    expect(r['source'], 'one_off');
  });

  test('TC-139 金額が空なら保存されず、entries の行の数が変わらない', () async {
    expect(await submit(amount: ''), isFalse);
    expect(await submit(amount: '0'), isFalse);
    expect(await rows(), isEmpty);
    expect(await submit(amount: '10'), isTrue);
    expect(await submit(amount: ''), isFalse);
    expect(await rows(), hasLength(1));
  });
}
