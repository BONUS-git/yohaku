/// 端末のローカルの暦日（時刻とタイムゾーンを持たない）。`YYYY-MM-DD` で読み書きする（`db.md`・G-012）。
class LocalDate implements Comparable<LocalDate> {
  /// 暦にない日は [ArgumentError]。
  factory LocalDate(int year, int month, int day) {
    final d = tryCreate(year, month, day);
    if (d == null) {
      throw ArgumentError('暦にない日付: $year-$month-$day');
    }
    return d;
  }

  const LocalDate._(this.year, this.month, this.day);

  /// 暦にない日なら null。
  static LocalDate? tryCreate(int year, int month, int day) {
    if (year < 1 || year > 9999) return null;
    final check = DateTime.utc(year, month, day);
    if (check.year != year || check.month != month || check.day != day) {
      return null;
    }
    return LocalDate._(year, month, day);
  }

  /// `YYYY-MM-DD`（半角の数字だけ）。それ以外・暦にない日は null。
  static LocalDate? tryParse(String text) {
    final m = RegExp(r'^([0-9]{4})-([0-9]{2})-([0-9]{2})$').firstMatch(text);
    if (m == null) return null;
    return tryCreate(int.parse(m.group(1)!), int.parse(m.group(2)!), int.parse(m.group(3)!));
  }

  /// `YYYY-MM-DD`。読めなければ [FormatException]。
  factory LocalDate.parse(String text) {
    final d = tryParse(text);
    if (d == null) {
      throw const FormatException('YYYY-MM-DD の暦の日付ではない');
    }
    return d;
  }

  /// [dt] の年月日（そのまま。UTC への換算はしない）。
  factory LocalDate.fromDateTime(DateTime dt) => LocalDate(dt.year, dt.month, dt.day);

  final int year;
  final int month;
  final int day;

  /// 曜日（`DateTime.monday`=1 … `DateTime.sunday`=7）。
  int get weekday => DateTime.utc(year, month, day).weekday;

  /// [days] 日あとの日（負なら前）。
  LocalDate addDays(int days) {
    final d = DateTime.utc(year, month, day + days);
    return LocalDate(d.year, d.month, d.day);
  }

  /// その月の日数。
  static int daysInMonth(int year, int month) => DateTime.utc(year, month + 1, 0).day;

  @override
  int compareTo(LocalDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  bool operator <(LocalDate other) => compareTo(other) < 0;
  bool operator <=(LocalDate other) => compareTo(other) <= 0;
  bool operator >(LocalDate other) => compareTo(other) > 0;
  bool operator >=(LocalDate other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is LocalDate && other.year == year && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}
