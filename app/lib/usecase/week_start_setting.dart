import '../domain/settings_repository.dart';
import '../domain/week_start.dart';

/// 操作「週の始まりを選ぶ」と、その読み出し（`api.md`・FR-032）。
class WeekStartSetting {
  WeekStartSetting(this._settings);

  final SettingsRepository _settings;

  static const String key = 'week_start';

  /// 今の週の始まり。行がない・知らない値は日曜。
  Future<WeekStart> read() async => WeekStart.parse(await _settings.get(key));

  /// 選んだ週の始まりを保存する。例外はそのまま返す（画面が元の選びに戻す）。
  Future<void> save(WeekStart value) => _settings.set(key, value.value);
}
