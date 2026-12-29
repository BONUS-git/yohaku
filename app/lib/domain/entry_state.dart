import 'entry.dart';
import 'local_date.dart';

/// 状態の判定（FR-005・G-012）。日付が今日以前なら実績、明日以後なら予定。
/// 今日は引数で受け取る（ドメインは I/O をしない）。
EntryState entryStateOf(LocalDate date, LocalDate today) => date <= today ? EntryState.actual : EntryState.planned;
