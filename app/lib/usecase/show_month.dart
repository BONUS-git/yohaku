import '../domain/clock.dart';
import '../domain/entry_repository.dart';
import '../domain/local_date.dart';
import '../domain/month_grid.dart';
import '../domain/month_totals.dart';
import '../domain/settings_repository.dart';
import '../domain/week_start.dart';

/// 月表示に出すもの（グリッド・日ごとの合計・月のサマリー）。
class MonthView {
  const MonthView({
    required this.year,
    required this.month,
    required this.today,
    required this.weeks,
    required this.totals,
    required this.weekStart,
  });

  final int year;
  final WeekStart weekStart;
  final int month;
  final LocalDate today;
  final List<List<LocalDate>> weeks;
  final MonthTotals totals;

  MonthSummary get summary => totals.summary;
}

/// 操作「月を出す」「月のサマリーを出す」（`api.md`・FR-006・FR-034）。読むだけで、書き込みはしない。
/// 今日は 1 回だけ取る。実績か予定かは見るたびに日付と今日から求める（確認の操作も書き換えもない）。
/// 予定（⑥・⑦）は段 3 が足す。週の始まりは設定 `week_start` を見るたびに読む（なければ日曜）。
class ShowMonth {
  ShowMonth(this._repo, this._clock, this._settings);

  final EntryRepository _repo;
  final Clock _clock;
  final SettingsRepository _settings;

  Future<MonthView> call(int year, int month) async {
    final today = _clock.today();
    // 設定を読めない（表がない古い DB など）ときも月は出す。日曜として読む（db.md）`[assumed]`。
    String? stored;
    try {
      stored = await _settings.get('week_start');
    } catch (_) {
      stored = null;
    }
    final weekStart = WeekStart.parse(stored);
    final entries = await _repo.inMonth(year, month);
    return MonthView(
      year: year,
      month: month,
      today: today,
      weeks: monthGrid(year, month, weekStart: weekStart.weekday),
      totals: totalMonth(entries, year, month, today),
      weekStart: weekStart,
    );
  }

  /// 今日の年月。
  LocalDate today() => _clock.today();
}
