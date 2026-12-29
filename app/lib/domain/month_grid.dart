import 'local_date.dart';

/// 月表示のマス（5 か 6 週 × 7 日）。[weekStart] は `DateTime.sunday`（既定）か `DateTime.monday`
/// （設定 `week_start` を `ShowMonth` が読んで渡す）。月の前後の日も含む。
List<List<LocalDate>> monthGrid(int year, int month, {int weekStart = DateTime.sunday}) {
  final first = LocalDate(year, month, 1);
  final lead = (first.weekday - weekStart + 7) % 7;
  final days = LocalDate.daysInMonth(year, month);
  final weeks = ((lead + days) / 7).ceil();
  final start = first.addDays(-lead);
  return [
    for (var w = 0; w < weeks; w++) [for (var d = 0; d < 7; d++) start.addDays(w * 7 + d)],
  ];
}
