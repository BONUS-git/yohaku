import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/data/app_database.dart';
import 'package:yohaku/data/drift_entry_repository.dart';
import 'package:yohaku/data/drift_settings_repository.dart';
import 'package:yohaku/domain/local_date.dart';
import 'package:yohaku/domain/week_start.dart';
import 'package:yohaku/usecase/show_month.dart';
import 'package:yohaku/usecase/week_start_setting.dart';

import '../support/fake_clock.dart';

// 週の始まりの設定と月を出す操作の結合（メモリ上の DB。ネットワークなし）。
void main() {
  late AppDatabase db;
  late DriftSettingsRepository settings;
  late ShowMonth show;
  late WeekStartSetting setting;

  setUp(() {
    db = AppDatabase.memory();
    settings = DriftSettingsRepository(db);
    show = ShowMonth(DriftEntryRepository(db), FakeClock(testToday), settings);
    setting = WeekStartSetting(settings);
  });

  tearDown(() => db.close());

  LocalDate firstCell(MonthView v) => v.weeks.first.first;

  test('TC-024 week_start の行がなければ週は日曜から、monday を保存すると月曜から始まる', () async {
    expect(await db.customSelect('SELECT * FROM settings').get(), isEmpty);
    expect(await setting.read(), WeekStart.sunday);

    // 2026-12-01 は火曜。日曜始まりは 11/29（日）、月曜始まりは 11/30（月）から
    var v = await show(2026, 12);
    expect(v.weekStart, WeekStart.sunday);
    expect(firstCell(v), LocalDate(2026, 11, 29));
    expect(v.weeks.first.first.weekday, DateTime.sunday);

    await setting.save(WeekStart.monday);
    expect(await setting.read(), WeekStart.monday);
    v = await show(2026, 12);
    expect(v.weekStart, WeekStart.monday);
    expect(firstCell(v), LocalDate(2026, 11, 30));
    expect(v.weeks.every((w) => w.first.weekday == DateTime.monday && w.length == 7), isTrue);
  });

  test('TC-024 前の月（2026 年 11 月）と次の月（2027 年 1 月）も、選んだ週の始まりで出る', () async {
    // 2026-11-01 は日曜、2027-01-01 は金曜
    var nov = await show(2026, 11);
    var jan = await show(2027, 1);
    expect(firstCell(nov), LocalDate(2026, 11, 1));
    expect(firstCell(jan), LocalDate(2026, 12, 27));

    await setting.save(WeekStart.monday);
    nov = await show(2026, 11);
    jan = await show(2027, 1);
    expect(firstCell(nov), LocalDate(2026, 10, 26));
    expect(firstCell(jan), LocalDate(2026, 12, 28));
    expect([nov.month, jan.month, jan.year], [11, 1, 2027]);
  });

  test('TC-024 新しい保存先（開き直し）から読んでも月曜のまま。日曜に戻すと日曜', () async {
    await setting.save(WeekStart.monday);
    final reopened = WeekStartSetting(DriftSettingsRepository(db)); // 同じ DB を別の部品で読む
    expect(await reopened.read(), WeekStart.monday);
    final v = await ShowMonth(DriftEntryRepository(db), FakeClock(testToday), DriftSettingsRepository(db))(2026, 12);
    expect(firstCell(v), LocalDate(2026, 11, 30));

    await setting.save(WeekStart.sunday);
    expect(await reopened.read(), WeekStart.sunday);
    expect((await db.customSelect('SELECT * FROM settings').get()), hasLength(1)); // 行は増えず、書き換わる
  });
}
