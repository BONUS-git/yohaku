import 'package:characters/characters.dart';

/// 入力の確かめ（`api.md` のドメインの関数「入力の確かめ」・FR-002・FR-038）。
/// 値は `security.md` の「経路ごとの断る条件と流量の上限」と同じ。

const int minAmountYen = 1;
const int maxAmountYen = 9999999999;
const int maxPayeeChars = 100;
const int maxMemoChars = 1000;

/// 確かめる欄。[label] は画面に出す欄の名前。
enum EntryField {
  amount('金額'),
  payee('利用先・内容'),
  memo('メモ');

  const EntryField(this.label);
  final String label;
}

/// 外れた理由。理由に入力の値は入れない（ログや画面に値を残さない）。
enum InputProblem {
  amountMissing('金額を入れてください'),
  amountNotInteger('金額は半角の数字の整数で入れてください'),
  amountTooSmall('金額は 1 円以上にしてください'),
  amountTooLarge('金額は 9,999,999,999 円までです'),
  payeeTooLong('利用先・内容は 100 字までです'),
  memoTooLong('メモは 1,000 字までです');

  const InputProblem(this.message);
  final String message;
}

class InputError {
  const InputError(this.field, this.problem);

  final EntryField field;
  final InputProblem problem;

  @override
  bool operator ==(Object other) => other is InputError && other.field == field && other.problem == problem;

  @override
  int get hashCode => Object.hash(field, problem);

  @override
  String toString() => 'InputError(${field.name}, ${problem.name})';
}

/// 確かめた結果。[errors] が空なら [amountYen] は 1〜9,999,999,999 の整数。
class EntryInputResult {
  const EntryInputResult(this.errors, this.amountYen);

  final List<InputError> errors;
  final int? amountYen;

  bool get isValid => errors.isEmpty;
}

/// 金額の文字列を確かめる。ASCII の数字だけを受ける `[assumed]`（全角・小数・符号つきの正の数・空白は断る）。
/// 負の数は [InputProblem.amountTooSmall]、桁数が 10 を超えるものは桁あふれの前に [InputProblem.amountTooLarge]。
InputProblem? checkAmountText(String text) => _parseAmount(text).$2;

(int?, InputProblem?) _parseAmount(String text) {
  if (text.isEmpty) return (null, InputProblem.amountMissing);
  if (RegExp(r'^-[0-9]+$').hasMatch(text)) return (null, InputProblem.amountTooSmall);
  if (!RegExp(r'^[0-9]+$').hasMatch(text)) return (null, InputProblem.amountNotInteger);
  final digits = text.replaceFirst(RegExp(r'^0+'), '');
  if (digits.length > 10) return (null, InputProblem.amountTooLarge);
  final value = digits.isEmpty ? 0 : int.parse(digits);
  if (value < minAmountYen) return (null, InputProblem.amountTooSmall);
  if (value > maxAmountYen) return (null, InputProblem.amountTooLarge);
  return (value, null);
}

/// 金額・利用先・メモを確かめる。字数は書記素（見た目の 1 文字）で数える `[assumed]`。
EntryInputResult validateEntryInput({required String amount, String? payee, String? memo}) {
  final errors = <InputError>[];
  final (value, problem) = _parseAmount(amount);
  if (problem != null) errors.add(InputError(EntryField.amount, problem));
  if (payee != null && payee.characters.length > maxPayeeChars) {
    errors.add(const InputError(EntryField.payee, InputProblem.payeeTooLong));
  }
  if (memo != null && memo.characters.length > maxMemoChars) {
    errors.add(const InputError(EntryField.memo, InputProblem.memoTooLong));
  }
  return EntryInputResult(List.unmodifiable(errors), errors.isEmpty ? value : null);
}
