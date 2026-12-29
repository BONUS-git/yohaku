import 'package:yohaku/domain/entry.dart';
import 'package:yohaku/domain/entry_repository.dart';
import 'package:yohaku/domain/local_date.dart';

/// 画面のテスト用のメモリ上の `EntryRepository`（drift を FakeAsync で動かさないため）。
class MemoryEntryRepository implements EntryRepository {
  final List<Entry> rows = [];

  @override
  Future<T> transaction<T>(Future<T> Function() action) => action();

  @override
  Future<int> save(NewEntry e) async {
    final id = rows.length + 1;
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

  @override
  Future<List<Entry>> onDay(LocalDate date) async => rows.where((r) => r.date == date).toList();

  @override
  Future<List<Entry>> inMonth(int year, int month) async =>
      rows.where((r) => r.date.year == year && r.date.month == month).toList();

  @override
  Future<void> delete(int id) async => rows.removeWhere((r) => r.id == id);
}
