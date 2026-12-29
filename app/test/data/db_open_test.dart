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

// TC-094: DB を開く関数の共通の設定（WAL・foreign_keys・secure_delete）と、消した行がファイルに残らないこと。
// DB はメモリ上でなく一時領域のファイル。ネットワークなし。
void main() {
  late Directory tmp;
  late Directory dataDir;
  final appData = AppDataDirectory(platform: TargetPlatform.android);
  const payee = 'テスト用 消す店';

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('yohaku_tc094_');
    dataDir = Directory('${tmp.path}/data');
  });

  tearDown(() async {
    await tmp.delete(recursive: true);
  });

  Future<Object?> pragma(AppDatabase db, String name) async {
    final rows = await db.customSelect('PRAGMA $name').get();
    return rows.single.data.values.first;
  }

  Future<String> filesText(Directory dir) async {
    final b = BytesBuilder();
    for (final suffix in ['', '-wal']) {
      final f = File('${dir.path}/$dbFileName$suffix');
      if (await f.exists()) b.add(await f.readAsBytes());
    }
    return latin1.decode(b.toBytes()); // 1 バイトを 1 字に写す（バイト列の部分一致に使う）
  }

  final needle = latin1.decode(utf8.encode(payee));

  test('TC-094 開くたびに journal_mode は wal、secure_delete と foreign_keys は 1。閉じて開き直しても同じ', () async {
    for (var i = 0; i < 2; i++) {
      final db = await openAppDatabase(appData, dataDir);
      expect(await pragma(db, 'journal_mode'), 'wal');
      expect(await pragma(db, 'secure_delete'), 1);
      expect(await pragma(db, 'foreign_keys'), 1);
      await db.close();
    }
    expect(File('${dataDir.path}/$dbFileName').existsSync(), isTrue);
  });

  test('TC-094 保存して消し、wal_checkpoint(TRUNCATE) のあと閉じると、消した利用先がファイルに残らない', () async {
    final db = await openAppDatabase(appData, dataDir);
    final repo = DriftEntryRepository(db);
    final id = await repo.save(NewEntry(
      amountYen: 1234,
      kind: EntryKind.expense,
      date: LocalDate(2026, 12, 15),
      source: EntrySource.manual,
      payee: payee,
    ));

    // 消す前は、ファイル（本体と -wal）にバイト列がある。ないと、消えたことを確かめたことにならない
    expect(await filesText(dataDir), contains(needle));

    await repo.delete(id);
    await db.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
    await db.close();

    expect(await filesText(dataDir), isNot(contains(needle)));
    final main = await File('${dataDir.path}/$dbFileName').readAsBytes();
    expect(main, isNotEmpty);
  });
}
