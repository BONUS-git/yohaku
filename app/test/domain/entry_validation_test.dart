import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/domain/entry_validation.dart';

// 入力の確かめ（`api.md` のドメインの関数・FR-002・FR-038）。ネットワークなし。
void main() {
  EntryInputResult check(String amount, {String? payee, String? memo}) =>
      validateEntryInput(amount: amount, payee: payee, memo: memo);

  void expectAmountError(String amount, InputProblem problem) {
    final r = check(amount);
    expect(r.errors, [InputError(EntryField.amount, problem)], reason: '金額「$amount」');
    expect(r.errors.single.field.label, '金額');
    expect(r.amountYen, isNull);
  }

  test('TC-008 金額の空・0・負の数・小数・数字でない文字を、欄「金額」と理由をつけて断る', () {
    expectAmountError('', InputProblem.amountMissing);
    expectAmountError('0', InputProblem.amountTooSmall);
    expectAmountError('-1', InputProblem.amountTooSmall);
    expectAmountError('1.5', InputProblem.amountNotInteger);
    expectAmountError('abc', InputProblem.amountNotInteger);
    expectAmountError('１', InputProblem.amountNotInteger); // 全角
    expectAmountError('1 ', InputProblem.amountNotInteger);
  });

  test('TC-008 1 円は通り、金額の整数が返る', () {
    final r = check('1');
    expect(r.isValid, isTrue);
    expect(r.errors, isEmpty);
    expect(r.amountYen, 1);
  });

  test('TC-135 理由に入力の値を入れない', () {
    for (final p in InputProblem.values) {
      expect(p.message, isNot(contains('秘密の値')));
    }
    expect(check('秘密の値').errors.single.problem.message, isNot(contains('秘密の値')));
  });

  test('TC-021 金額: 9,999,999,999 は通り、10,000,000,000 は断る（桁あふれの前に桁数で断る）', () {
    expect(check('9999999999').amountYen, 9999999999);
    expectAmountError('10000000000', InputProblem.amountTooLarge);
    expectAmountError('99999999999999999999999999', InputProblem.amountTooLarge);
    expect(check('0000000001').amountYen, 1);
  });

  test('TC-021 利用先: 100 字は通り、101 字は断る', () {
    expect(check('1', payee: 'あ' * 100).isValid, isTrue);
    final r = check('1', payee: 'あ' * 101);
    expect(r.errors, [const InputError(EntryField.payee, InputProblem.payeeTooLong)]);
    expect(r.amountYen, isNull);
  });

  test('TC-021 メモ: 1,000 字は通り、1,001 字は断る', () {
    expect(check('1', memo: 'あ' * 1000).isValid, isTrue);
    final r = check('1', memo: 'あ' * 1001);
    expect(r.errors, [const InputError(EntryField.memo, InputProblem.memoTooLong)]);
  });

  test('TC-021 字は書記素で数える: 結合した絵文字 👨‍👩‍👧 は 1 字', () {
    const family = '👨‍👩‍👧';
    expect(check('1', payee: family * 100).isValid, isTrue);
    expect(check('1', payee: family * 101).isValid, isFalse);
    expect(check('1', memo: family * 1000).isValid, isTrue);
    expect(check('1', memo: family * 1001).isValid, isFalse);
  });

  test('TC-021 複数の欄が外れたら、欄ごとに返す', () {
    final r = check('', payee: 'あ' * 101, memo: 'あ' * 1001);
    expect(r.errors.map((e) => e.field), [EntryField.amount, EntryField.payee, EntryField.memo]);
  });
}
