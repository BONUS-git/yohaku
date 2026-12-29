import 'package:flutter/widgets.dart';

import '../domain/entry.dart' show Entry, EntryState;
import '../domain/local_date.dart';
import '../domain/manual_entry_form.dart' show weekdayLabel;
import '../domain/month_totals.dart';
import '../usecase/delete_entry.dart';
import '../usecase/edit_entry.dart';
import '../usecase/save_manual_entry.dart';
import '../usecase/show_day.dart';
import '../usecase/show_month.dart';
import 'dashed_border.dart';
import 'day_screen.dart';
import 'entry_row.dart';
import 'entry_screen.dart';
import 'palette.dart';
import 'yen_format.dart';

const double _wideBreakpoint = 900;
const List<String> _weekdayLabels = ['月', '火', '水', '木', '金', '土', '日']; // DateTime.monday = 1 から

/// 月表示と月のサマリー（モック `index.html`・`design/notes.md`）。
/// 週の始まりは設定（`ShowMonth` が読んで `MonthView.weekStart` で返す）。日のマスを押すと日の詳細を開く。
/// 凡例の下に、今日の分の一覧と「手で入れる」を置く。下の帯は `app_shell.dart`。撮って記録は別チケット。
/// [active] が false から true になったら出し直す（設定を変えて戻ったとき）。
class MonthScreen extends StatefulWidget {
  const MonthScreen({
    super.key,
    required this.showMonth,
    required this.showDay,
    required this.saveManualEntry,
    required this.editEntry,
    required this.deleteEntry,
    this.active = true,
  });

  final ShowMonth showMonth;
  final ShowDay showDay;
  final SaveManualEntry saveManualEntry;
  final EditEntry editEntry;
  final DeleteEntry deleteEntry;
  final bool active;

  @override
  State<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends State<MonthScreen> with WidgetsBindingObserver {
  late int _year;
  late int _month;
  MonthView? _view;
  DayView? _todayView; // 表示中の月によらず、いつも今日の分
  bool _failed = false;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    final today = widget.showMonth.today();
    _year = today.year;
    _month = today.month;
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didUpdateWidget(MonthScreen old) {
    super.didUpdateWidget(old);
    if (!old.active && widget.active) _load();
  }

  /// 前面に戻ったら今日を取り直して出し直す（`async.md` の「状態の切り替え」）。
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    final seq = ++_seq;
    try {
      final v = await widget.showMonth(_year, _month);
      final t = await widget.showDay(v.today);
      if (!mounted || seq != _seq) return;
      setState(() {
        _view = v;
        _todayView = t;
        _failed = false;
      });
    } catch (_) {
      if (!mounted || seq != _seq) return;
      setState(() => _failed = true); // ログに出さない（security.md）
    }
  }

  /// 手入力の画面を今日から開く。保存して戻ったら出し直す。
  Future<void> _openEntry() async {
    final saved = await openManualEntry(context, widget.saveManualEntry);
    if (saved && mounted) _load();
  }

  /// 日の詳細を開く。戻ったら出し直す。
  Future<void> _openDay(LocalDate date) async {
    await openDayDetail(
      context,
      showDay: widget.showDay,
      saveManualEntry: widget.saveManualEntry,
      editEntry: widget.editEntry,
      deleteEntry: widget.deleteEntry,
      date: date,
    );
    if (mounted) _load();
  }

  /// 今日の一覧の行から編集の画面を開く。保存・削除して戻ったら出し直す。
  Future<void> _editEntry(Entry e) async {
    final changed = await openEntryEdit(context, widget.editEntry, widget.deleteEntry, e);
    if (changed && mounted) _load();
  }

  void _move(int delta) {
    final d = DateTime.utc(_year, _month + delta, 1);
    setState(() {
      _year = d.year;
      _month = d.month;
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: 'month-screen',
      container: true,
      child: ColoredBox(
        color: Palette.paper,
        child: DefaultTextStyle(
          style: const TextStyle(
            color: Palette.ink,
            fontSize: 16,
            height: 1.6,
            fontFamily: Palette.sans,
            fontFamilyFallback: ['Noto Sans JP', 'Yu Gothic', 'Meiryo', 'sans-serif'],
            decoration: TextDecoration.none,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
          child: LayoutBuilder(builder: (context, c) {
            final wide = c.maxWidth >= _wideBreakpoint;
            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 1040 : 480),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(wide ? 32 : 16, 0, wide ? 32 : 16, wide ? 32 : 24), // 下の帯は app_shell.dart が下に置く
                    child: _body(wide),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _body(bool wide) {
    final view = _view;
    final header = _header();
    if (view == null) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        header,
        if (_failed) const Text('月を読み込めませんでした。', style: TextStyle(color: Palette.muted, fontSize: 13)),
      ]);
    }
    final summary = _Summary(
      summary: view.summary,
      wide: wide,
      thisMonth: view.year == view.today.year && view.month == view.today.month,
      month: view.month,
    );
    final main = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _Calendar(
        view: view,
        weekStart: view.weekStart.weekday,
        wide: wide,
        onOpenDay: _openDay,
        onSwipe: (v) {
          if (v < -200) _move(1);
          if (v > 200) _move(-1);
        },
      ),
      const _Legend(),
      _TodayList(view: _todayView, onEdit: _editEntry, onAdd: _openEntry),
      if (view.totals.days.isEmpty) const _EmptyHint(),
    ]);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      header,
      if (wide)
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 2, child: main),
          const SizedBox(width: 40),
          Expanded(flex: 1, child: summary),
        ])
      else ...[summary, main],
    ]);
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _NavButton(identifier: 'month-prev', label: '前の月', glyph: '‹', onTap: () => _move(-1)),
          const SizedBox(width: 12),
          Semantics(
            identifier: 'month-title',
            header: true,
            container: true,
            child: Text(
              '$_year年$_month月',
              style: const TextStyle(
                fontFamily: Palette.serif,
                fontFamilyFallback: ['Yu Mincho', 'Noto Serif JP', 'serif'],
                fontSize: 22,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
          const SizedBox(width: 12),
          _NavButton(identifier: 'month-next', label: '次の月', glyph: '›', onTap: () => _move(1)),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.identifier, required this.label, required this.glyph, required this.onTap});

  final String identifier;
  final String label;
  final String glyph;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: identifier,
      label: label,
      button: true,
      container: true,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44), // 押せる領域は 44px 以上
          child: Center(
            child: Text(glyph, style: const TextStyle(color: Palette.muted, fontSize: 20)),
          ),
        ),
      ),
    );
  }
}

/// 月のサマリー: 3 つの数字を文として並べる。グラフ・評価は出さない。
class _Summary extends StatelessWidget {
  const _Summary({required this.summary, required this.wide, required this.thisMonth, required this.month});

  final MonthSummary summary;
  final bool wide;

  /// 表示中の月が今月か。今月以外は、その月の値を「N月の…」の見出しで出す `[assumed]`。
  final bool thisMonth;
  final int month;

  @override
  Widget build(BuildContext context) {
    final p = thisMonth ? '今月' : '$month月';
    final items = [
      _item('month-summary-actual-expense', '${p}の支出（実績）', summary.actualExpense, income: false, planned: false),
      _item('month-summary-planned-expense', thisMonth ? 'この先の予定支出' : '$month月の予定支出', summary.plannedExpense,
          income: false, planned: true),
      _item('month-summary-planned-income', '${p}の予定収入', summary.plannedIncome, income: true, planned: true),
    ];
    const rule = BorderSide(color: Palette.rule);
    final Widget body;
    if (wide) {
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < 3; i++)
          DecoratedBox(
            decoration: BoxDecoration(border: i == 0 ? null : const Border(top: rule)),
            child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: items[i]),
          ),
      ]);
    } else {
      body = IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var i = 0; i < 3; i++)
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(border: i == 0 ? null : const Border(left: rule)),
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: items[i]),
              ),
            ),
        ]),
      );
    }
    return Semantics(
      identifier: 'month-summary',
      container: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Palette.accent, width: 2), bottom: rule),
        ),
        child: body,
      ),
    );
  }

  Widget _item(String id, String title, int yen, {required bool income, required bool planned}) {
    final amount = summaryAmount(yen, income: income);
    return Semantics(
      identifier: id,
      container: true,
      excludeSemantics: true,
      label: '$title $amount円',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 12, color: Palette.muted, height: 1.6)),
        Text.rich(
          TextSpan(children: [
            TextSpan(text: amount),
            const TextSpan(text: '円', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400)),
          ]),
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.clip,
          style: TextStyle(fontSize: 17, fontWeight: planned ? FontWeight.w400 : FontWeight.w600),
        ),
      ]),
    );
  }
}

class _Calendar extends StatelessWidget {
  const _Calendar({
    required this.view,
    required this.weekStart,
    required this.wide,
    required this.onSwipe,
    required this.onOpenDay,
  });

  final MonthView view;
  final int weekStart;
  final bool wide;
  final void Function(double velocity) onSwipe;
  final void Function(LocalDate date) onOpenDay;

  @override
  Widget build(BuildContext context) {
    final labels = [for (var i = 0; i < 7; i++) _weekdayLabels[(weekStart - 1 + i) % 7]];
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: (d) => onSwipe(d.primaryVelocity ?? 0),
      child: Semantics(
        identifier: 'month-grid',
        container: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            for (final l in labels)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(l,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, color: Palette.muted, height: 1.6)),
                ),
              ),
          ]),
          for (final week in view.weeks)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final date in week)
                Expanded(child: _DayCell(view: view, date: date, wide: wide, onTap: () => onOpenDay(date))),
            ]),
        ]),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.view, required this.date, required this.wide, required this.onTap});

  final MonthView view;
  final LocalDate date;
  final bool wide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final inMonth = date.year == view.year && date.month == view.month;
    final isToday = date == view.today;
    final total = inMonth ? view.totals.days[date] : null;
    final amountSize = wide ? 13.0 : 10.0;

    final number = Container(
      constraints: const BoxConstraints(minWidth: 22),
      padding: const EdgeInsets.symmetric(horizontal: 2),
      decoration: isToday ? BoxDecoration(color: Palette.accent, borderRadius: BorderRadius.circular(11)) : null,
      child: Text(
        '${date.day}',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: wide ? 15 : 13,
          height: 1.6,
          color: isToday ? Palette.onAccent : (inMonth ? Palette.ink : Palette.muted),
        ),
      ),
    );

    final children = <Widget>[
      Align(alignment: Alignment.centerLeft, child: number),
      if (total != null && total.expense > 0)
        _Amount(text: cellAmount(total.expense, income: false), planned: total.state == EntryState.planned, income: false, size: amountSize),
      if (total != null && total.income > 0)
        _Amount(text: cellAmount(total.income, income: true), planned: total.state == EntryState.planned, income: true, size: amountSize),
    ];

    final cell = Container(
      height: wide ? 104 : 74,
      padding: EdgeInsets.symmetric(horizontal: wide ? 6 : 1, vertical: wide ? 6 : 3),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Palette.rule))),
      clipBehavior: Clip.hardEdge,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );

    if (!inMonth) {
      return ExcludeSemantics(child: cell); // 月の外の日は押せず、読み上げない
    }
    return Semantics(
      identifier: 'day-$date',
      container: true,
      excludeSemantics: true,
      button: true,
      label: _label(isToday, total),
      onTap: onTap,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: cell),
    );
  }

  String _label(bool isToday, DayTotal? total) {
    final b = StringBuffer('${date.month}月${date.day}日');
    if (isToday) b.write('、今日');
    if (total != null) {
      final s = total.state == EntryState.planned ? '予定' : '実績';
      if (total.expense > 0) b.write('、支出 ${groupDigits(total.expense)}円（$s）');
      if (total.income > 0) b.write('、収入 ${groupDigits(total.income)}円（$s）');
    }
    return b.toString();
  }
}

/// マスの金額。10px で 1 行に収め、はみ出す分は隠す。予定は点線の枠と薄い字（色だけに頼らない）。
class _Amount extends StatelessWidget {
  const _Amount({required this.text, required this.planned, required this.income, required this.size});

  final String text;
  final bool planned;
  final bool income;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = income ? Palette.income : (planned ? Palette.muted : Palette.ink);
    final label = Text(
      text,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.clip,
      style: TextStyle(fontSize: size, height: 1.45, letterSpacing: -0.03 * size, color: color),
    );
    if (!planned) return label;
    return Padding(
      padding: const EdgeInsets.only(top: 1),
      child: DashedBorder(
        color: income ? Palette.income : Palette.muted,
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 1), child: label),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 12, color: Palette.muted, height: 1.6);
    return Semantics(
      identifier: 'month-legend',
      container: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Wrap(spacing: 16, runSpacing: 6, children: [
          Text.rich(TextSpan(children: [
            TextSpan(text: '1,000', style: TextStyle(fontSize: 12, color: Palette.ink)),
            TextSpan(text: ' 支出（実績）'),
          ]), style: style),
          Row(mainAxisSize: MainAxisSize.min, children: const [
            DashedBorder(color: Palette.muted, child: Padding(padding: EdgeInsets.symmetric(horizontal: 1), child: Text('1,000', style: style))),
            Text(' 予定（点線）', style: style),
          ]),
          Text.rich(TextSpan(children: [
            TextSpan(text: '+1,000', style: TextStyle(fontSize: 12, color: Palette.income)),
            TextSpan(text: ' 収入'),
          ]), style: style),
        ]),
      ),
    );
  }
}

/// 今日の一覧（モック `index.html`）。今日の分があるときだけ、見出しと行を出す。
/// 入口「手で入れる」は今日の一覧の下に置く（今日の分がなくても出す）。
class _TodayList extends StatelessWidget {
  const _TodayList({required this.view, required this.onEdit, required this.onAdd});

  final DayView? view;
  final void Function(Entry entry) onEdit;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final v = view;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (v != null && v.rows.isNotEmpty)
        Semantics(
          identifier: 'month-today-list',
          container: true,
          child: Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '今日 ${v.date.month}月${v.date.day}日（${weekdayLabel(v.date)}）',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, height: 1.4),
                ),
              ),
              DecoratedBox(
                decoration: const BoxDecoration(border: Border(top: BorderSide(color: Palette.rule))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (final r in v.rows)
                    EntryRow(
                      identifier: 'today-entry-${r.entry.id}',
                      entry: r.entry,
                      planned: r.state == EntryState.planned,
                      onTap: () => onEdit(r.entry),
                    ),
                ]),
              ),
            ]),
          ),
        ),
      _EntryButton(onTap: onAdd),
    ]);
  }
}

/// 入口「手で入れる」（`.btn.small` の見た目。押せる領域は 44px 以上）。
class _EntryButton extends StatelessWidget {
  const _EntryButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Semantics(
          identifier: 'month-manual-entry',
          label: '手で入れる',
          button: true,
          container: true,
          excludeSemantics: true,
          onTap: onTap,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: Palette.ink),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text('手で入れる', style: TextStyle(fontSize: 14)),
            ),
          ),
        ),
      ),
    );
  }
}

/// 空の月の案内。補助の文字で 1 行だけ。絵・ダイアログ・閉じる操作・権限の要求は出さない。
class _EmptyHint extends StatelessWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: 'month-empty-hint',
      container: true,
      child: const Padding(
        padding: EdgeInsets.only(top: 16),
        child: Text(
          '「撮って記録」と「手で入れる」で記録できます。',
          style: TextStyle(fontSize: 13, color: Palette.muted, height: 1.6),
        ),
      ),
    );
  }
}
