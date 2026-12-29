import 'package:yohaku/domain/clock.dart';
import 'package:yohaku/domain/local_date.dart';

/// テスト用の今日。固定した日を返す。
class FakeClock implements Clock {
  FakeClock(this._today);

  LocalDate _today;

  @override
  LocalDate today() => _today;

  void set(LocalDate d) => _today = d;
}

/// テストの「今日」（TC-012・TC-013 の G-012 の境目と同じ日）。
final LocalDate testToday = LocalDate(2026, 12, 15);
