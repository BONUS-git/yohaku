import 'local_date.dart';

/// 端末のローカルの今日（差し替え口。`api.md`）。
abstract class Clock {
  LocalDate today();
}
