/// アプリの画面の一覧（TC-108）。画面を足すときは、`design/notes.md` の画面の表に行（モックのファイルと見せる FR）を
/// 足してから、ここに足す。FR にない画面は足さない（REQ-022）。
class AppScreenInfo {
  const AppScreenInfo(this.identifier, this.mockFile);

  /// 画面の根の `Semantics` の `identifier`（`ui/*.dart` の `identifier: '…-screen'` と同じ）。
  final String identifier;

  /// `design/notes.md` の画面の表の「ファイル」の列と同じ。
  final String mockFile;
}

const List<AppScreenInfo> appScreens = [
  AppScreenInfo('month-screen', 'index.html'),
  AppScreenInfo('day-screen', 'day.html'),
  AppScreenInfo('entry-screen', 'entry.html'),
  AppScreenInfo('settings-screen', 'settings.html'),
];

/// 設定の画面の項目（TC-108）。`key` は `db.md` の `settings` の鍵、`fr` はその鍵の FR。
/// 画面の項目を足すときは、`settings` の表に鍵を足してから、ここに足す。
class SettingsItemInfo {
  const SettingsItemInfo(this.identifier, this.key, this.fr);

  final String identifier;
  final String key;
  final String fr;
}

const List<SettingsItemInfo> settingsItems = [
  SettingsItemInfo('settings-week-start', 'week_start', 'FR-032'),
];
