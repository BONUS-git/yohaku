import 'entry_validation.dart';
import 'local_date.dart';

/// 手入力の画面の欄（Flutter に依存しない。画面から切り離した入力の確かめ。FR-004・FR-031）。
enum ManualEntryFormField { amount, date, payee, memo }

const String dateInvalidMessage = '日付は 2026-12-15 の形の暦の日付で入れてください';

/// 日付を選ばずに始めると今日、日付から始めるとその日（FR-004・FR-031）。
LocalDate initialEntryDate({required LocalDate today, LocalDate? from}) => from ?? today;

const List<String> _weekdayNames = ['月', '火', '水', '木', '金', '土', '日']; // DateTime.monday = 1 から

/// 曜日の 1 字（日〜土）。
String weekdayLabel(LocalDate date) => _weekdayNames[date.weekday - 1];

/// 画面の確かめの結果。[errors] は欄ごとの理由（入力の値は入れない）。
class ManualEntryFormCheck {
  const ManualEntryFormCheck(this.errors, this.date);

  final Map<ManualEntryFormField, String> errors;
  final LocalDate? date;

  bool get isValid => errors.isEmpty;
}

ManualEntryFormField _fieldOf(EntryField f) => switch (f) {
      EntryField.amount => ManualEntryFormField.amount,
      EntryField.payee => ManualEntryFormField.payee,
      EntryField.memo => ManualEntryFormField.memo,
    };

/// 保存の操作が断った結果を欄ごとの理由に写す。
Map<ManualEntryFormField, String> formErrorsOf(List<InputError> errors) => {
      for (final e in errors) _fieldOf(e.field): e.problem.message,
    };

/// 金額・日付・利用先・メモを確かめる。日付は `YYYY-MM-DD` の暦の日だけ受ける `[assumed]`。
ManualEntryFormCheck checkManualEntryForm({
  required String amount,
  required String date,
  required String payee,
  required String memo,
}) {
  final checked = validateEntryInput(amount: amount, payee: payee, memo: memo);
  final errors = formErrorsOf(checked.errors);
  final parsed = LocalDate.tryParse(date);
  if (parsed == null) errors[ManualEntryFormField.date] = dateInvalidMessage;
  return ManualEntryFormCheck(Map.unmodifiable(errors), parsed);
}
