import '../domain/clock.dart';
import '../domain/local_date.dart';

/// 端末のローカルの暦日（時刻とタイムゾーンは持たない。`db.md`）。
class SystemClock implements Clock {
  const SystemClock();

  @override
  LocalDate today() => LocalDate.fromDateTime(DateTime.now());
}
