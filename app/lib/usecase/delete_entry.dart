import '../domain/entry.dart';
import '../domain/entry_repository.dart';

/// エントリを消した結果。
enum DeleteEntryResult {
  deleted,

  /// 保存した定期の回（`recurring_id` あり）は消さない（`api.md`）。DB には触れていない。
  refusedRecurring,
}

/// 操作「エントリを削除する」（`api.md`・FR-033・`db.md` の「データのライフサイクル」）。
/// 1 トランザクションで消し、確定したあとに `-wal` を空にする（`PRAGMA wal_checkpoint(TRUNCATE)`。TC-095）。
/// 画像を消す処理は、画像を持つ段 2 の YOH-034 が足す（段 1 の `image_path` はいつも NULL）。
class DeleteEntry {
  DeleteEntry(this._repo);

  final EntryRepository _repo;

  Future<DeleteEntryResult> call(Entry entry) async {
    if (entry.recurringId != null) return DeleteEntryResult.refusedRecurring;
    await _repo.transaction(() => _repo.delete(entry.id));
    await _repo.checkpointWal(); // トランザクションの外
    return DeleteEntryResult.deleted;
  }
}
