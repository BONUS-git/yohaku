import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/domain/local_date.dart';
import 'package:yohaku/domain/manual_entry_form.dart';

import '../support/fake_clock.dart';

// 手入力の入力の確かめ（部品。純粋な Dart・ネットワークなし）。値はテスト用の偽の値。
ManualEntryFormCheck _check({String amount = '1280', String date = '2026-12-15', String payee = '', String memo = ''}) =>
    checkManualEntryForm(amount: amount, date: date, payee: payee, memo: memo);

void main() {
  test('TC-139 既定の日付は、何も渡さないと今日・日付を渡すとその日', () {
    expect(initialEntryDate(today: testToday), LocalDate(2026, 12, 15));
    expect(initialEntryDate(today: testToday, from: LocalDate(2026, 12, 20)), LocalDate(2026, 12, 20));
  });

  test('TC-139 金額は 1〜9,999,999,999 の半角の整数だけ通す（ADR 0001）', () {
    for (final bad in ['', '0', '1.5', '12a', '10000000000']) {
      final r = _check(amount: bad);
      expect(r.isValid, isFalse, reason: bad);
      expect(r.errors.keys, contains(ManualEntryFormField.amount), reason: bad);
    }
    expect(_check(amount: '1').isValid, isTrue);
    expect(_check(amount: '9999999999').isValid, isTrue);
  });

  test('TC-139 利用先は 100 字・メモは 1,000 字まで（書記素で数える）', () {
    const family = '👨‍👩‍👧';
    expect(_check(payee: family * 100).isValid, isTrue);
    expect(_check(payee: family * 101).errors.keys, contains(ManualEntryFormField.payee));
    expect(_check(memo: family * 1000).isValid, isTrue);
    expect(_check(memo: family * 1001).errors.keys, contains(ManualEntryFormField.memo));
  });

  test('TC-139 日付は YYYY-MM-DD の暦の日だけ通す', () {
    for (final bad in ['2026-02-30', '2026/12/15', '']) {
      expect(_check(date: bad).errors.keys, contains(ManualEntryFormField.date), reason: bad);
      expect(_check(date: bad).date, isNull);
    }
    expect(_check(date: '2026-12-20').date, LocalDate(2026, 12, 20));
  });

  test('TC-139 理由の文に入力の値が入らない', () {
    final r = _check(amount: '12a', date: '2026-13-99', payee: 'x' * 101);
    for (final m in r.errors.values) {
      expect(m, isNot(contains('12a')));
      expect(m, isNot(contains('2026-13-99')));
      expect(m, isNot(contains('xxx')));
    }
    expect(r.errors.length, 3);
  });

  test('TC-139 曜日の 1 字を返す', () {
    expect(weekdayLabel(LocalDate(2026, 12, 15)), '火');
    expect(weekdayLabel(LocalDate(2026, 12, 20)), '日');
  });
}
