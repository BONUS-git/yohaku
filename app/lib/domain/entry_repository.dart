import 'entry.dart';
import 'local_date.dart';

/// `entries` の読み書きの差し替え口（`api.md`）。段 1 で使うメソッド（保存・日と月の取得・直す・削除・`-wal` を空にする）だけ置く。
/// `saveOccurrences`・`setImagePath` などは、使うチケットが足す。
abstract class EntryRepository {
  /// 1 操作 1 トランザクション。[action] の中の保存を 1 つにまとめ、例外なら戻す。
  Future<T> transaction<T>(Future<T> Function() action);

  /// 1 行を作って id を返す。`''` の利用先・メモは NULL で保存する。`image_path` は入れない。
  Future<int> save(NewEntry entry);

  /// その日のエントリ（id の順）。
  Future<List<Entry>> onDay(LocalDate date);

  /// その月のエントリ（日付・id の順）。
  Future<List<Entry>> inMonth(int year, int month);

  /// 1 行の直せる 5 項目を直す（UPDATE 1 文）。直した行があれば true。発生元・画像・定期の列は変えない。
  Future<bool> update(int id, EntryChange change);

  /// 物理削除（1 文だけ）。確定のあとの `wal_checkpoint` は削除の操作が持つ。
  Future<void> delete(int id);

  /// `PRAGMA wal_checkpoint(TRUNCATE)`。`-wal` を空にする。トランザクションの外で呼ぶ。
  Future<void> checkpointWal();
}
