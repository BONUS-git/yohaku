import 'entry.dart';
import 'entry_state.dart';
import 'local_date.dart';

/// 1 日の合計（支出・収入は別々。状態は日付と今日から決まる）。
class DayTotal {
  const DayTotal({required this.date, required this.expense, required this.income, required this.state});

  final LocalDate date;
  final int expense;
  final int income;
  final EntryState state;

  bool get isEmpty => expense == 0 && income == 0;
}

/// 月のサマリーの 3 つの値だけ（`api.md`・FR-034）。
class MonthSummary {
  const MonthSummary({required this.actualExpense, required this.plannedExpense, required this.plannedIncome});

  /// 今月の支出（実績）。
  final int actualExpense;

  /// この先の予定支出。
  final int plannedExpense;

  /// 今月の予定収入。
  final int plannedIncome;

  @override
  bool operator ==(Object other) =>
      other is MonthSummary &&
      other.actualExpense == actualExpense &&
      other.plannedExpense == plannedExpense &&
      other.plannedIncome == plannedIncome;

  @override
  int get hashCode => Object.hash(actualExpense, plannedExpense, plannedIncome);
}

class MonthTotals {
  const MonthTotals({required this.days, required this.summary});

  /// 金額のある日だけ。
  final Map<LocalDate, DayTotal> days;
  final MonthSummary summary;
}

/// 月の集計（`api.md`）。月の外の行と `skipped` の行は数えない。実績と予定は `entryStateOf`（G-012）。
MonthTotals totalMonth(Iterable<Entry> entries, int year, int month, LocalDate today) {
  final expense = <LocalDate, int>{};
  final income = <LocalDate, int>{};
  var actualExpense = 0;
  var plannedExpense = 0;
  var plannedIncome = 0;
  for (final e in entries) {
    if (e.skipped || e.date.year != year || e.date.month != month) continue;
    final planned = entryStateOf(e.date, today) == EntryState.planned;
    if (e.kind == EntryKind.expense) {
      expense[e.date] = (expense[e.date] ?? 0) + e.amountYen;
      if (planned) {
        plannedExpense += e.amountYen;
      } else {
        actualExpense += e.amountYen;
      }
    } else {
      income[e.date] = (income[e.date] ?? 0) + e.amountYen;
      if (planned) plannedIncome += e.amountYen;
    }
  }
  final days = <LocalDate, DayTotal>{
    for (final d in {...expense.keys, ...income.keys})
      d: DayTotal(date: d, expense: expense[d] ?? 0, income: income[d] ?? 0, state: entryStateOf(d, today)),
  };
  return MonthTotals(
    days: days,
    summary: MonthSummary(actualExpense: actualExpense, plannedExpense: plannedExpense, plannedIncome: plannedIncome),
  );
}
