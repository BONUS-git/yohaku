import '../domain/clock.dart';
import '../domain/entry.dart';
import '../domain/entry_repository.dart';
import '../domain/entry_validation.dart';
import '../domain/local_date.dart';

/// 手入力で保存する結果。
sealed class ManualEntryResult {
  const ManualEntryResult();
}

class ManualEntrySaved extends ManualEntryResult {
  const ManualEntrySaved(this.id, this.source);

  final int id;
  final EntrySource source;
}

/// 入力が外れた。DB には触れていない。
class ManualEntryRejected extends ManualEntryResult {
  const ManualEntryRejected(this.errors);

  final List<InputError> errors;
}

/// 操作「手入力で保存する」（`api.md`・FR-031・FR-018）。
/// 金額だけ必須。発生元は作るときの日付で決める: 明日以後なら `one_off`、今日以前なら `manual`。
/// 作ったあとで日付を編集しても発生元は変えない（編集の操作は別チケット）。
class SaveManualEntry {
  SaveManualEntry(this._repo, this._clock);

  final EntryRepository _repo;
  final Clock _clock;

  /// 今日（画面の日付の既定に使う）。
  LocalDate today() => _clock.today();

  Future<ManualEntryResult> call({
    required String amount,
    required LocalDate date,
    EntryKind kind = EntryKind.expense,
    String payee = '',
    String memo = '',
  }) async {
    final today = _clock.today(); // 今日は 1 回だけ取る
    final checked = validateEntryInput(amount: amount, payee: payee, memo: memo);
    if (!checked.isValid) return ManualEntryRejected(checked.errors);

    final source = date > today ? EntrySource.oneOff : EntrySource.manual;
    final id = await _repo.transaction(
      () => _repo.save(
        NewEntry(
          amountYen: checked.amountYen!,
          kind: kind,
          date: date,
          source: source,
          payee: payee,
          memo: memo,
        ),
      ),
    );
    return ManualEntrySaved(id, source);
  }
}
