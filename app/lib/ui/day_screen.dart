import 'package:flutter/widgets.dart';

import '../domain/entry.dart' show Entry, EntryState;
import '../domain/local_date.dart';
import '../domain/manual_entry_form.dart' show weekdayLabel;
import '../usecase/delete_entry.dart';
import '../usecase/edit_entry.dart';
import '../usecase/save_manual_entry.dart';
import '../usecase/show_day.dart';
import 'app_tabs.dart';
import 'entry_row.dart';
import 'entry_screen.dart';
import 'palette.dart';
import 'yen_format.dart';

const double _wideBreakpoint = 900;

/// 日の詳細を開く（月表示の日のマスから）。閉じたら戻る。画面の移りは 0 秒 `[assumed]`。
Future<void> openDayDetail(
  BuildContext context, {
  required ShowDay showDay,
  required SaveManualEntry saveManualEntry,
  required EditEntry editEntry,
  required DeleteEntry deleteEntry,
  required LocalDate date,
}) {
  return Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (context, animation, secondary) => DayScreen(
        showDay: showDay,
        saveManualEntry: saveManualEntry,
        editEntry: editEntry,
        deleteEntry: deleteEntry,
        date: date,
      ),
    ),
  );
}

/// 日の詳細（モック `day.html` の段 1 の部分: お金の一覧と、直す・消す・足す入口）。
/// カレンダーの予定・定期項目の回・「カレンダーで予定を作る」は段 3・段 4 が足す。下に操作の帯を置く。
class DayScreen extends StatefulWidget {
  const DayScreen({
    super.key,
    required this.showDay,
    required this.saveManualEntry,
    required this.editEntry,
    required this.deleteEntry,
    required this.date,
  });

  final ShowDay showDay;
  final SaveManualEntry saveManualEntry;
  final EditEntry editEntry;
  final DeleteEntry deleteEntry;
  final LocalDate date;

  @override
  State<DayScreen> createState() => _DayScreenState();
}

class _DayScreenState extends State<DayScreen> {
  late LocalDate _date = widget.date;
  DayView? _view;
  bool _failed = false;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final seq = ++_seq;
    try {
      final v = await widget.showDay(_date);
      if (!mounted || seq != _seq) return;
      setState(() {
        _view = v;
        _failed = false;
      });
    } catch (_) {
      if (!mounted || seq != _seq) return;
      setState(() => _failed = true); // ログに出さない（security.md）
    }
  }

  void _move(int delta) {
    setState(() {
      _date = _date.addDays(delta);
      _view = null;
    });
    _load();
  }

  Future<void> _edit(Entry e) async {
    final changed = await openEntryEdit(context, widget.editEntry, widget.deleteEntry, e);
    if (changed && mounted) _load();
  }

  Future<void> _add() async {
    final saved = await openManualEntry(context, widget.saveManualEntry, date: _date);
    if (saved && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Semantics(
      identifier: 'day-screen',
      container: true,
      child: ColoredBox(
        color: Palette.paper,
        child: Column(children: [
          Expanded(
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
                      constraints: BoxConstraints(maxWidth: wide ? 560 : 480),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16, top, 16, 24),
                        child: _body(),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          // 下の操作の帯。押すと日の詳細を閉じて、そのタブを出す（モック `day.html`）
          AppTabBar(current: AppTabsScope.of(context).current, onSelect: (tab) => goToTab(context, tab)),
        ]),
      ),
    );
  }

  Widget _body() {
    const small = TextStyle(fontSize: 13, color: Palette.muted, height: 1.6);
    final view = _view;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _header(),
      if (view == null) ...[
        if (_failed) const Text('この日を読み込めませんでした。', style: small),
      ] else ...[
        Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(_caption(view), style: small)),
        _list(view),
        Padding(
          padding: const EdgeInsets.only(top: 24),
          child: _Tap(
            identifier: 'add-entry',
            label: 'この日にお金を足す',
            onTap: _add,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: Palette.accent, borderRadius: BorderRadius.circular(6)),
              child: const Text('＋ この日にお金を足す',
                  style: TextStyle(color: Palette.onAccent, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ],
    ]);
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Tap(
          identifier: 'day-back',
          label: '${_date.month}月に戻る',
          onTap: () => Navigator.of(context).pop(),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('‹ ${_date.month}月', style: const TextStyle(fontSize: 15, color: Palette.muted)),
          ),
        ),
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          _Tap(
            identifier: 'day-prev',
            label: '前の日',
            onTap: () => _move(-1),
            child: const SizedBox(
              width: 44,
              child: Center(child: Text('‹', style: TextStyle(color: Palette.muted, fontSize: 20))),
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            identifier: 'day-title',
            header: true,
            container: true,
            child: Text(
              '${_date.month}月${_date.day}日（${weekdayLabel(_date)}）',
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
          _Tap(
            identifier: 'day-next',
            label: '次の日',
            onTap: () => _move(1),
            child: const SizedBox(
              width: 44,
              child: Center(child: Text('›', style: TextStyle(color: Palette.muted, fontSize: 20))),
            ),
          ),
        ]),
      ]),
    );
  }

  /// 「今日。」「明日。」「昨日。」（当たる日だけ）に続けて、その日の合計。
  String _caption(DayView v) {
    final b = StringBuffer();
    final diff = DateTime.utc(v.date.year, v.date.month, v.date.day)
        .difference(DateTime.utc(v.today.year, v.today.month, v.today.day))
        .inDays;
    switch (diff) {
      case 0:
        b.write('今日。');
      case 1:
        b.write('明日。');
      case -1:
        b.write('昨日。');
    }
    b.write(v.isActualDay ? 'この日の支出 ${groupDigits(v.expenseYen)}円' : 'この日の予定支出 ${groupDigits(v.expenseYen)}円');
    if (v.incomeYen > 0) b.write('・収入 +${groupDigits(v.incomeYen)}円');
    return b.toString();
  }

  Widget _list(DayView v) {
    const small = TextStyle(fontSize: 13, color: Palette.muted, height: 1.6);
    return Semantics(
      identifier: 'day-list',
      container: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: Palette.rule))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (v.rows.isEmpty)
          Semantics(
            identifier: 'day-empty',
            container: true,
            child: const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text('この日の記録はありません。', style: small),
            ),
          )
        else ...[
          for (final r in v.rows)
            EntryRow(
              identifier: 'entry-${r.entry.id}',
              entry: r.entry,
              planned: r.state == EntryState.planned,
              onTap: () => _edit(r.entry),
            ),
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text('日付が過ぎると、確認の操作なしに実績になります。', style: small),
          ),
        ],
        ]),
      ),
    );
  }
}

/// 押せる部品。押せる領域は 44px 以上。
class _Tap extends StatelessWidget {
  const _Tap({required this.identifier, required this.label, required this.onTap, required this.child});

  final String identifier;
  final String label;
  final VoidCallback onTap;
  final Widget child;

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
        child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 44), child: child),
      ),
    );
  }
}
