import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' show Database;

import '../app_data_directory.dart';
import 'schema.dart';

/// DB のファイル名（`db.md` の「置き場所と共通の決まり」）。
const String dbFileName = 'yohaku.sqlite';

/// 開くたびに動く設定（`db.md`・TC-094）: WAL・外部キー・消した行の上書き。
/// `NativeDatabase` の `setup:` に渡すので、接続を開くたびに動く。
void applyConnectionPragmas(Database db) {
  db.execute('PRAGMA journal_mode = WAL');
  db.execute('PRAGMA foreign_keys = ON');
  db.execute('PRAGMA secure_delete = ON');
}

/// drift の `GeneratedDatabase` を、表の定義の生成なしで使う（ADR 0017）。
/// 文は SQL と引数（`Variable`）で書く。値を SQL の文字列に連結しない。
class AppDatabase extends GeneratedDatabase {
  AppDatabase(super.executor);

  /// 結合のテスト用のメモリ上の DB。
  AppDatabase.memory() : super(NativeDatabase.memory(setup: applyConnectionPragmas));

  @override
  int get schemaVersion => schemaVersion1;

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          for (final sql in schemaV1Statements) {
            await customStatement(sql);
          }
        },
        // 表を足す前の版 1 の DB（`settings` がない）にも表を作る（`db.md`・TC-141）。データは消さない。
        beforeOpen: (details) async {
          await customStatement(settingsCreateStatement);
        },
        onUpgrade: (m, from, to) async {
          if (from > to) {
            // 新しい版の DB を古いアプリで開かない。データは消さない（`db.md`）。
            throw StateError('DB の版（$from）がこのアプリの版（$to）より新しい。開かない');
          }
          // 版 1 から上の移す処理は、版を上げるチケットが足す（`async.md` の ⑤）。
          throw StateError('版 $from から $to へ移す手順がない');
        },
      );
}

/// DB を開く。ファイルは [appData] の `ensure` が**返した**ディレクトリの下の `yohaku.sqlite`。
/// ほかの置き場を受け取る引数は持たない（OS のバックアップから外す印を付けるため。ADR 0008・TC-133）。
Future<AppDatabase> openAppDatabase(AppDataDirectory appData, Directory dataDir) async {
  final dir = await appData.ensure(dataDir);
  final file = File('${dir.path}${Platform.pathSeparator}$dbFileName');
  return AppDatabase(NativeDatabase(file, setup: applyConnectionPragmas));
}
