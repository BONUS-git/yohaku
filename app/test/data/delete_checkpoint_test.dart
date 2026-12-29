import 'dart:convert';
import 'dart:io';
import 'dart:typed_data' show BytesBuilder;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/app_data_directory.dart';
import 'package:yohaku/data/app_database.dart';
import 'package:yohaku/data/drift_entry_repository.dart';
import 'package:yohaku/domain/entry.dart';
import 'package:yohaku/domain/local_date.dart';
import 'package:yohaku/usecase/delete_entry.dart';

import '../support/memory_entry_repository.dart';

// TC-095: 削除の操作が戻った時点で、確定のあとの wal_checkpoint(TRUNCATE) が済んでいる。
// DB はメモリ上でなく一時領域のファイル（DB を開く関数で開き、そのまま使う）。ネットワークなし。値は偽の値。
void main() {
  late Directory tmp;
  late Directory dataDir;
  final appData = AppDataDirectory(platform: TargetPlatform.android);
  const payee = 'テスト用 消す店';
  final needle = latin1.decode(utf8.encode(payee)); // 1 バイトを 1 字に写す（バイト列の部分一致に使う）

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('yohaku_tc095_');
    dataDir = Directory('${tmp.path}/data');
  });

  tearDown(() async {
    await tmp.delete(recursive: true);
  });

  Future<String> filesText() async {
    final b = BytesBuilder();
    for (final suffix in ['', '-wal']) {
      final f = File('${dataDir.path}/$dbFileName$suffix');
      if (await f.exists()) b.add(await f.readAsBytes());
    }
    return latin1.decode(b.toBytes());
  }

  test('TC-095 削除の操作が戻った時点で -wal が空で、消した利用先がファイルに残らず、行は entries にない', () async {
    final db = await openAppDatabase(appData, dataDir);
    try {
      final repo = DriftEntryRepository(db);
      final id = await repo.save(NewEntry(
        amountYen: 1234,
        kind: EntryKind.expense,
        date: LocalDate(2026, 12, 15),
        source: EntrySource.manual,
        payee: payee,
      ));
      expect(await filesText(), contains(needle)); // 消す前は、ファイルにバイト列がある

      final entry = (await repo.onDay(LocalDate(2026, 12, 15))).single;
      expect(entry.id, id);
      expect(await DeleteEntry(repo)(entry), DeleteEntryResult.deleted);

      // DB を閉じる前に確かめる（操作の中で checkpoint が済んでいること）
      final wal = File('${dataDir.path}/$dbFileName-wal');
      expect(!wal.existsSync() || wal.lengthSync() == 0, isTrue);
      expect(await filesText(), isNot(contains(needle)));
      final left = await db.customSelect('SELECT COUNT(*) AS n FROM entries').get();
      expect(left.single.data['n'], 0);
    } finally {
      await db.close();
    }
  });

  test('TC-095 呼ぶ順は「トランザクションの始め → 削除 → 確定 → checkpoint」。定期の回では、どちらも呼ばない', () async {
    final mem = MemoryEntryRepository();
    await mem.save(NewEntry(amountYen: 100, kind: EntryKind.expense, date: LocalDate(2026, 12, 15), source: EntrySource.manual));
    mem.events.clear();
    expect(await DeleteEntry(mem)(mem.rows.single), DeleteEntryResult.deleted);
    expect(mem.events, ['begin', 'delete', 'commit', 'checkpoint']);

    final rec = MemoryEntryRepository();
    rec.addRecurring(
      NewEntry(amountYen: 100, kind: EntryKind.expense, date: LocalDate(2026, 12, 15), source: EntrySource.recurring),
      recurringId: 3,
    );
    expect(await DeleteEntry(rec)(rec.rows.single), DeleteEntryResult.refusedRecurring);
    expect(rec.deletes, 0);
    expect(rec.checkpoints, 0);
    expect(rec.events, isEmpty);
  });
}
