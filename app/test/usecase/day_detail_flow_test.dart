import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/data/app_database.dart';
import 'package:yohaku/data/drift_entry_repository.dart';
import 'package:yohaku/domain/entry.dart';
import 'package:yohaku/domain/entry_validation.dart';
import 'package:yohaku/domain/local_date.dart';
import 'package:yohaku/domain/manual_entry_form.dart';
import 'package:yohaku/usecase/delete_entry.dart';
import 'package:yohaku/usecase/edit_entry.dart';
import 'package:yohaku/usecase/save_manual_entry.dart';
import 'package:yohaku/usecase/show_day.dart';

import '../support/fake_clock.dart';
import '../support/memory_entry_repository.dart';

// 日の詳細の操作（日を出す・直す・消す・その日から足す）を、実際の DB（メモリ上）で確かめる。
// widget は使わない（drift を FakeAsync で動かさないため、画面のテストと分ける）。ネットワークなし。値は偽の値。
void main() {
  final day = LocalDate(2026, 12, 15);
  const family = '👨‍👩‍👧'; // 書記素で 1 字（コード単位では 8）

  group('実際の DB（メモリ上）', () {
    late AppDatabase db;
    late DriftEntryRepository repo;
    late FakeClock clock;
    late SaveManualEntry save;
    late EditEntry edit;
    late DeleteEntry delete;

    setUp(() {
      db = AppDatabase.memory();
      repo = DriftEntryRepository(db);
      clock = FakeClock(testToday);
      save = SaveManualEntry(repo, clock);
      edit = EditEntry(repo);
      delete = DeleteEntry(repo);
    });

    tearDown(() => db.close());

    Future<List<Map<String, Object?>>> rows() async =>
        (await db.customSelect('SELECT * FROM entries ORDER BY id').get()).map((r) => r.data).toList();

    Future<int> add({String amount = '1234', String payee = 'テスト用 店', String memo = ''}) async {
      final r = await save(amount: amount, date: day, payee: payee, memo: memo);
      return (r as ManualEntrySaved).id;
    }

    test('TC-027 日を出すと、その日のエントリが一覧に出る（今日なら実績、今日が前なら予定）', () async {
      await add();
      await save(amount: '500', date: day, kind: EntryKind.income);
      await save(amount: '999', date: day.addDays(1)); // ほかの日は出ない

      final actual = await ShowDay(repo, clock)(day);
      expect(actual.rows, hasLength(2));
      expect(actual.rows.every((r) => r.state == EntryState.actual), isTrue);
      expect(actual.expenseYen, 1234);
      expect(actual.incomeYen, 500);

      final planned = await ShowDay(repo, FakeClock(LocalDate(2026, 12, 14)))(day);
      expect(planned.rows.every((r) => r.state == EntryState.planned), isTrue);
      expect(planned.isActualDay, isFalse);
    });

    test('TC-027 編集すると entries の値が変わり、発生元は変わらない', () async {
      final id = await add(memo: '前のメモ');
      final before = (await rows()).single;
      final r = await edit(id, amount: '2500', date: LocalDate(2026, 12, 20), kind: EntryKind.income, payee: '', memo: '');
      expect(r, isA<EntryEdited>());

      final after = (await rows()).single;
      expect(after['amount_yen'], 2500);
      expect(after['kind'], 'income');
      expect(after['date'], '2026-12-20');
      expect(after['payee'], isNull);
      expect(after['memo'], isNull);
      expect(after['source'], before['source']); // 発生元は変えない
      expect(after['source'], 'manual');
      expect(after['image_path'], before['image_path']);
      expect(after['recurring_id'], before['recurring_id']);
      expect(after['created_at'], before['created_at']);
    });

    test('TC-027 直す行がなければ「見つからない」を返す', () async {
      final r = await edit(999, amount: '10', date: day, kind: EntryKind.expense);
      expect(r, isA<EntryEditNotFound>());
    });

    test('TC-027 削除すると entries から行が消え、一覧からも消える', () async {
      final id = await add();
      await add(payee: '残る店');
      final target = (await ShowDay(repo, clock)(day)).rows.firstWhere((r) => r.entry.id == id).entry;
      expect(await delete(target), DeleteEntryResult.deleted);

      final left = await rows();
      expect(left, hasLength(1));
      expect(left.single['payee'], '残る店');
      expect((await ShowDay(repo, clock)(day)).rows, hasLength(1));
    });

    test('TC-027 その日から追加すると、日付はその日', () async {
      final date = initialEntryDate(today: clock.today(), from: day.addDays(3));
      expect(date.toString(), '2026-12-18');
      final check = checkManualEntryForm(amount: '800', date: date.toString(), payee: '', memo: '');
      expect(check.isValid, isTrue);
      await save(amount: '800', date: check.date!);
      expect((await rows()).single['date'], '2026-12-18');
    });

    test('TC-027 定期の回は削除しない（DB に触れない）', () async {
      final mem = MemoryEntryRepository();
      final id = mem.addRecurring(
        NewEntry(amountYen: 2500, kind: EntryKind.expense, date: day, source: EntrySource.recurring),
        recurringId: 7,
      );
      final r = await DeleteEntry(mem)(mem.rows.single);
      expect(r, DeleteEntryResult.refusedRecurring);
      expect(mem.events, isEmpty);
      expect(mem.rows.single.id, id);
    });

    group('TC-097 編集の断る条件', () {
      Future<void> expectRejected(String field, {String? amount, String? payee, String? memo}) async {
        final id = await add(memo: '元のメモ');
        final before = await rows();
        final r = await edit(
          id,
          amount: amount ?? '1234',
          date: day,
          kind: EntryKind.expense,
          payee: payee ?? 'テスト用 店',
          memo: memo ?? '元のメモ',
        );
        expect(r, isA<EntryEditRejected>(), reason: field);
        final errors = (r as EntryEditRejected).errors;
        expect(errors, hasLength(1), reason: field);
        expect(errors.single.field.name, field);
        expect(await rows(), before); // 値も行の数も変わらない
      }

      test('金額 10,000,000,000 は断る', () => expectRejected('amount', amount: '10000000000'));
      test('利用先 101 字（👨‍👩‍👧 を 1 字に含む）は断る', () => expectRejected('payee', payee: '${'あ' * 100}$family'));
      test('メモ 1,001 字は断る', () => expectRejected('memo', memo: 'a' * 1001));

      test('金額 9,999,999,999・利用先 100 字・メモ 1,000 字なら保存できる', () async {
        final id = await add();
        final payee = '${'あ' * 99}$family'; // 書記素で 100 字。コード単位では 100 を超える
        expect(payee.length, greaterThan(100));
        final memo = 'a' * 1000;
        final r = await edit(id, amount: '9999999999', date: day, kind: EntryKind.expense, payee: payee, memo: memo);
        expect(r, isA<EntryEdited>());
        final row = (await rows()).single;
        expect(row['amount_yen'], 9999999999);
        expect(row['payee'], payee);
        expect(row['memo'], memo);
      });
    });
  });

  group('TC-097 編集の保存は入力の確かめを必ず通す', () {
    test('空・0・1.5・桁あふれでは update が 0 回', () async {
      final mem = MemoryEntryRepository();
      final id = await mem.save(NewEntry(amountYen: 1234, kind: EntryKind.expense, date: day, source: EntrySource.manual));
      final edit = EditEntry(mem);
      for (final bad in ['', '0', '1.5', '10000000000']) {
        final r = await edit(id, amount: bad, date: day, kind: EntryKind.expense);
        expect(r, isA<EntryEditRejected>(), reason: bad);
        expect((r as EntryEditRejected).errors.single.field, EntryField.amount, reason: bad);
      }
      expect(mem.updates, 0);
      expect(mem.events, ['save']); // トランザクションも開かない
      expect(mem.rows.single.amountYen, 1234);

      expect(await edit(id, amount: '10', date: day, kind: EntryKind.expense), isA<EntryEdited>());
      expect(mem.updates, 1);
    });
  });
}
