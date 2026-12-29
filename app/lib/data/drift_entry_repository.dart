import 'package:drift/drift.dart';

import '../domain/entry.dart';
import '../domain/entry_repository.dart';
import '../domain/local_date.dart';
import 'app_database.dart';
import 'schema.dart';

/// `EntryRepository` の drift の実装。値はすべて `Variable` で渡す（文字列を SQL に連結しない。TC-018）。
/// ログは出さない（`security.md` の「ログに出さないもの」）。
class DriftEntryRepository implements EntryRepository {
  DriftEntryRepository(this._db, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  @override
  Future<T> transaction<T>(Future<T> Function() action) => _db.transaction(action);

  @override
  Future<int> save(NewEntry entry) {
    final stamp = _now().toUtc().toIso8601String();
    return _db.customInsert(
      'INSERT INTO entries (amount_yen, kind, date, payee, memo, source, created_at, updated_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable<int>(entry.amountYen),
        Variable<String>(entry.kind.dbValue),
        Variable<String>(entry.date.toString()),
        Variable<String>(_nullIfEmpty(entry.payee)),
        Variable<String>(_nullIfEmpty(entry.memo)),
        Variable<String>(entry.source.dbValue),
        Variable<String>(stamp),
        Variable<String>(stamp),
      ],
    );
  }

  @override
  Future<List<Entry>> onDay(LocalDate date) async {
    final rows = await _db.customSelect(
      'SELECT ${entriesColumns.join(', ')} FROM entries WHERE date = ? ORDER BY id',
      variables: [Variable<String>(date.toString())],
    ).get();
    return rows.map((r) => _toEntry(r.data)).toList();
  }

  @override
  Future<List<Entry>> inMonth(int year, int month) async {
    final first = LocalDate(year, month, 1);
    final last = LocalDate(year, month, LocalDate.daysInMonth(year, month));
    final rows = await _db.customSelect(
      'SELECT ${entriesColumns.join(', ')} FROM entries WHERE date >= ? AND date <= ? ORDER BY date, id',
      variables: [Variable<String>(first.toString()), Variable<String>(last.toString())],
    ).get();
    return rows.map((r) => _toEntry(r.data)).toList();
  }

  @override
  Future<bool> update(int id, EntryChange change) async {
    final n = await _db.customUpdate(
      'UPDATE entries SET amount_yen = ?, kind = ?, date = ?, payee = ?, memo = ?, updated_at = ? WHERE id = ?',
      variables: [
        Variable<int>(change.amountYen),
        Variable<String>(change.kind.dbValue),
        Variable<String>(change.date.toString()),
        Variable<String>(_nullIfEmpty(change.payee)),
        Variable<String>(_nullIfEmpty(change.memo)),
        Variable<String>(_now().toUtc().toIso8601String()),
        Variable<int>(id),
      ],
      updateKind: UpdateKind.update,
    );
    return n > 0;
  }

  @override
  Future<void> checkpointWal() async {
    await _db.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
  }

  @override
  Future<void> delete(int id) async {
    await _db.customUpdate(
      'DELETE FROM entries WHERE id = ?',
      variables: [Variable<int>(id)],
      updateKind: UpdateKind.delete,
    );
  }

  static String? _nullIfEmpty(String? s) => (s == null || s.isEmpty) ? null : s;

  static Entry _toEntry(Map<String, Object?> d) => Entry(
        id: d['id']! as int,
        amountYen: d['amount_yen']! as int,
        kind: EntryKind.fromDb(d['kind']! as String),
        date: LocalDate.parse(d['date']! as String),
        payee: d['payee'] as String?,
        memo: d['memo'] as String?,
        source: EntrySource.fromDb(d['source']! as String),
        imagePath: d['image_path'] as String?,
        importKey: d['import_key'] as String?,
        recurringId: d['recurring_id'] as int?,
        skipped: (d['skipped']! as int) == 1,
        createdAt: d['created_at']! as String,
        updatedAt: d['updated_at']! as String,
      );
}
