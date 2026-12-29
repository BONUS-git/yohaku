/// 週の始まり（`settings.week_start`。FR-032）。値は `db.md` の `sunday`・`monday`。
enum WeekStart {
  sunday('sunday', DateTime.sunday),
  monday('monday', DateTime.monday);

  const WeekStart(this.value, this.weekday);

  /// `settings` に保存する値。
  final String value;

  /// `DateTime.sunday`・`DateTime.monday`（月表示のグリッドの引数）。
  final int weekday;

  /// 読むとき: 値がない・`monday` 以外は日曜（PRE-133。壊れた値で止まらない）`[assumed]`。
  static WeekStart parse(String? stored) => stored == 'monday' ? monday : sunday;
}
