import '../domain/clock.dart';
import '../domain/entry.dart';
import '../domain/entry_repository.dart';
import '../domain/entry_state.dart';
import '../domain/local_date.dart';

/// 日の詳細の 1 行。実績か予定かは日付と今日から求めた値（列には持たない）。
class DayRow {
  const DayRow(this.entry, this.state);

  final Entry entry;
  final EntryState state;
}

/// 日の詳細に出すもの。合計は、スキップした回を数えない。
class DayView {
  const DayView({
    required this.date,
    required this.today,
    required this.rows,
    required this.expenseYen,
    required this.incomeYen,
  });

  final LocalDate date;
  final LocalDate today;
  final List<DayRow> rows;
  final int expenseYen;
  final int incomeYen;

  /// その日が今日以前か（実績の日か）。
  bool get isActualDay => date <= today;
}

/// 操作「日を出す」（`api.md`・FR-033）の読む部分。読むだけで、書き込みはしない。
/// 今日は 1 回だけ取る。予定の欄（段 3）と定期の回（段 4）は、それぞれのチケットが足す。
class ShowDay {
  ShowDay(this._repo, this._clock);

  final EntryRepository _repo;
  final Clock _clock;

  /// 今日。
  LocalDate today() => _clock.today();

  Future<DayView> call(LocalDate date) async {
    final today = _clock.today();
    final entries = await _repo.onDay(date);
    final state = entryStateOf(date, today);
    var expense = 0;
    var income = 0;
    for (final e in entries) {
      if (e.skipped) continue;
      if (e.kind == EntryKind.expense) {
        expense += e.amountYen;
      } else {
        income += e.amountYen;
      }
    }
    return DayView(
      date: date,
      today: today,
      rows: [for (final e in entries) DayRow(e, state)],
      expenseYen: expense,
      incomeYen: income,
    );
  }
}
