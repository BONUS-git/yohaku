import 'package:yohaku/domain/entry.dart';
import 'package:yohaku/domain/entry_repository.dart';
import 'package:yohaku/domain/local_date.dart';

/// 画面のテスト用のメモリ上の `EntryRepository`（drift を FakeAsync で動かさないため）。
/// 呼んだ回数を数え、呼んだ順を [events] に残す（`begin`・`commit`・`save`・`update`・`delete`・`checkpoint`）。
class MemoryEntryRepository implements EntryRepository {
  final List<Entry> rows = [];
  final List<String> events = [];
  int updates = 0;
  int deletes = 0;
  int checkpoints = 0;
  int _nextId = 1; // 削除のあとも、使った id は使い回さない

  @override
  Future<T> transaction<T>(Future<T> Function() action) async {
    events.add('begin');
    final r = await action();
    events.add('commit');
    return r;
  }

  @override
  Future<int> save(NewEntry e) async {
    events.add('save');
    final id = _nextId++;
    rows.add(Entry(
      id: id,
      amountYen: e.amountYen,
      kind: e.kind,
      date: e.date,
      payee: e.payee,
      memo: e.memo,
      source: e.source,
      imagePath: null,
      importKey: null,
      recurringId: null,
      skipped: false,
      createdAt: 't',
      updatedAt: 't',
    ));
    return id;
  }

  /// テスト用: 定期の回（`recurring_id` あり）の行を足す。
  int addRecurring(NewEntry e, {required int recurringId}) {
    final id = _nextId++;
    rows.add(Entry(
      id: id,
      amountYen: e.amountYen,
      kind: e.kind,
      date: e.date,
      payee: e.payee,
      memo: e.memo,
      source: EntrySource.recurring,
      imagePath: null,
      importKey: null,
      recurringId: recurringId,
      skipped: false,
      createdAt: 't',
      updatedAt: 't',
    ));
    return id;
  }

  @override
  Future<List<Entry>> onDay(LocalDate date) async => rows.where((r) => r.date == date).toList();

  @override
  Future<List<Entry>> inMonth(int year, int month) async =>
      rows.where((r) => r.date.year == year && r.date.month == month).toList();

  @override
  Future<bool> update(int id, EntryChange c) async {
    events.add('update');
    updates++;
    final i = rows.indexWhere((r) => r.id == id);
    if (i < 0) return false;
    final o = rows[i];
    String? nullIfEmpty(String? s) => (s == null || s.isEmpty) ? null : s;
    rows[i] = Entry(
      id: o.id,
      amountYen: c.amountYen,
      kind: c.kind,
      date: c.date,
      payee: nullIfEmpty(c.payee),
      memo: nullIfEmpty(c.memo),
      source: o.source,
      imagePath: o.imagePath,
      importKey: o.importKey,
      recurringId: o.recurringId,
      skipped: o.skipped,
      createdAt: o.createdAt,
      updatedAt: 'u',
    );
    return true;
  }

  @override
  Future<void> delete(int id) async {
    events.add('delete');
    deletes++;
    rows.removeWhere((r) => r.id == id);
  }

  @override
  Future<void> checkpointWal() async {
    events.add('checkpoint');
    checkpoints++;
  }
}
