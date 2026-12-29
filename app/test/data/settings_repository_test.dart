import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/data/app_database.dart';
import 'package:yohaku/data/drift_settings_repository.dart';
import 'package:yohaku/data/schema.dart';
import 'package:yohaku/domain/week_start.dart';
import 'package:yohaku/usecase/week_start_setting.dart';

// `settings` の保存先（メモリ上の DB。ネットワークなし）。値はテスト用の偽の値。
void main() {
  late AppDatabase db;
  late DriftSettingsRepository repo;

  setUp(() {
    db = AppDatabase.memory();
    repo = DriftSettingsRepository(db);
  });

  tearDown(() => db.close());

  test('TC-141 settings の表は版 1 の DDL にあり、列は key・value だけ', () async {
    final cols = await db.customSelect('PRAGMA table_info(settings)').get();
    expect(cols.map((r) => r.data['name']).toList(), settingsColumns);
    expect(cols.firstWhere((r) => r.data['name'] == 'key').data['pk'], 1);
  });

  test('TC-141 settings の表がない版 1 の古い DB を開くと表を作り、書けて読め、既にある行は残る', () async {
    final old = AppDatabase(NativeDatabase.memory(setup: (raw) {
      applyConnectionPragmas(raw);
      raw.execute('CREATE TABLE entries (id INTEGER PRIMARY KEY)');
      raw.execute('INSERT INTO entries (id) VALUES (7)');
      raw.execute('PRAGMA user_version = 1');
    }));
    addTearDown(old.close);
    final oldRepo = DriftSettingsRepository(old);
    expect(await oldRepo.get('week_start'), isNull);
    await oldRepo.set('week_start', 'monday');
    expect(await oldRepo.get('week_start'), 'monday');
    expect(await old.customSelect('SELECT id FROM entries').get(), hasLength(1));
  });

  test('TC-141 読む: 行がなければ null、書くと読め、同じ鍵への 2 回目は行を増やさず書き換える', () async {
    expect(await repo.get('week_start'), isNull);
    await repo.set('week_start', 'monday');
    expect(await repo.get('week_start'), 'monday');
    await repo.set('week_start', 'sunday');
    expect(await repo.get('week_start'), 'sunday');
    expect(await db.customSelect('SELECT * FROM settings').get(), hasLength(1));
  });

  test('TC-141 決まりの外の鍵と値は書かず、エラーの文に入れた値を出さない', () async {
    const secret = 'テスト用 秘密の値';
    for (final c in [
      ['no_such_key', 'monday'],
      ['week_start', 'tuesday'],
      ['week_start', secret],
      ['delete_image_after_ocr', '2'],
    ]) {
      await expectLater(
        repo.set(c[0], c[1]),
        throwsA(isA<ArgumentError>().having((e) => e.toString(), 'message', allOf(
          isNot(contains(c[1])),
          isNot(contains(secret)),
        ))),
        reason: '${c[0]}',
      );
    }
    expect(await db.customSelect('SELECT * FROM settings').get(), isEmpty);
    // 3 つの鍵の決まりの中の値は書ける
    await repo.set('delete_image_after_ocr', '1');
    await repo.set('visible_calendars', '[]');
    await repo.set('week_start', 'monday');
    expect(await db.customSelect('SELECT * FROM settings').get(), hasLength(3));
  });

  test('TC-141 値は SQL の文字列に連結しない（引用符を含む鍵でも表は壊れず、行も増えない）', () async {
    await expectLater(repo.set("week_start'; DROP TABLE settings; --", 'monday'), throwsArgumentError);
    expect(await repo.get("x' OR '1'='1"), isNull);
    expect(await db.customSelect("SELECT name FROM sqlite_master WHERE name = 'settings'").get(), hasLength(1));
  });

  test('TC-141 保存された値が知らない値や空でも、週の始まりは日曜として読む', () async {
    final setting = WeekStartSetting(repo);
    for (final v in ['tuesday', '', 'MONDAY', 'monday ']) {
      await db.customStatement("INSERT OR REPLACE INTO settings (key, value) VALUES ('week_start', '$v')");
      expect(await setting.read(), WeekStart.sunday, reason: '"$v"');
    }
    await db.customStatement("INSERT OR REPLACE INTO settings (key, value) VALUES ('week_start', NULL)");
    expect(await setting.read(), WeekStart.sunday);
    await db.customStatement("INSERT OR REPLACE INTO settings (key, value) VALUES ('week_start', 'monday')");
    expect(await setting.read(), WeekStart.monday);
  });
}
