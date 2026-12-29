import '../domain/entry.dart';
import '../domain/entry_repository.dart';
import '../domain/entry_validation.dart';
import '../domain/local_date.dart';

/// エントリを直す結果。
sealed class EditEntryResult {
  const EditEntryResult();
}

class EntryEdited extends EditEntryResult {
  const EntryEdited();
}

/// 入力が外れた。DB には触れていない。
class EntryEditRejected extends EditEntryResult {
  const EntryEditRejected(this.errors);

  final List<InputError> errors;
}

/// 直す行がなかった（別の操作で消えた）。
class EntryEditNotFound extends EditEntryResult {
  const EntryEditNotFound();
}

/// 操作「エントリを直す」（`api.md`・FR-033）。保存の前に入力の確かめを必ず通す（FR-038）。
/// 直せるのは金額・種別・日付・利用先・メモだけ。発生元は変えない（FR-018）。
class EditEntry {
  EditEntry(this._repo);

  final EntryRepository _repo;

  Future<EditEntryResult> call(
    int id, {
    required String amount,
    required LocalDate date,
    required EntryKind kind,
    String payee = '',
    String memo = '',
  }) async {
    final checked = validateEntryInput(amount: amount, payee: payee, memo: memo);
    if (!checked.isValid) return EntryEditRejected(checked.errors);

    final found = await _repo.transaction(
      () => _repo.update(
        id,
        EntryChange(amountYen: checked.amountYen!, kind: kind, date: date, payee: payee, memo: memo),
      ),
    );
    return found ? const EntryEdited() : const EntryEditNotFound();
  }
}
