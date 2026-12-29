import 'entry.dart';
import 'local_date.dart';

/// `entries` の読み書きの差し替え口（`api.md`）。段 1 で使うメソッドだけ置く。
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

  /// 物理削除（1 文だけ）。確定のあとの `wal_checkpoint` は削除の操作が持つ。
  Future<void> delete(int id);
}
