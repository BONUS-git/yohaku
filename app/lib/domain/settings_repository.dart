/// `settings` の鍵（`db.md` の「`settings`（設定）」。これ以外の鍵は書かない）。
const List<String> settingsKeys = ['visible_calendars', 'week_start', 'delete_image_after_ocr'];

/// 設定の読み書き（`api.md` の `SettingsRepository`）。値は文字列で、鍵ごとの決まりは [checkSetting]。
abstract class SettingsRepository {
  /// 行がなければ `null`（既定の値は読む側が決める）。
  Future<String?> get(String key);

  /// 鍵の行を作るか書き換える。決まりの外の鍵・値は [ArgumentError]（入れた値は文に入れない）。
  Future<void> set(String key, String value);
}

/// 書く前の確かめ。実装はどれも、書く前にこれを通す。エラーの文に値を入れない（`security.md`）。
void checkSetting(String key, String value) {
  if (!settingsKeys.contains(key)) {
    throw ArgumentError('settings: 知らない鍵');
  }
  final ok = switch (key) {
    'week_start' => value == 'sunday' || value == 'monday',
    'delete_image_after_ocr' => value == '0' || value == '1',
    _ => true, // visible_calendars の中身（JSON の配列）は FR-022 の段が確かめる `[assumed]`
  };
  if (!ok) throw ArgumentError('settings: 決まりの外の値');
}
