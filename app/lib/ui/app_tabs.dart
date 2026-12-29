import 'package:flutter/widgets.dart';

import 'palette.dart';

/// 下の操作の帯のタブ。段 1 はカレンダーと設定の 2 つ。`tab-recurring` は YOH-037 が足す。
enum AppTab {
  month('tab-month', 'カレンダー'),
  settings('tab-settings', '設定');

  const AppTab(this.identifier, this.label);

  final String identifier;
  final String label;
}

/// 今のタブ。月表示と設定の切り替えと、日の詳細の帯の「どのタブか」を持つ。
class AppTabs extends ChangeNotifier {
  AppTab _current = AppTab.month;

  AppTab get current => _current;

  void select(AppTab tab) {
    if (tab == _current) return;
    _current = tab;
    notifyListeners();
  }
}

/// Navigator の上に置き、積んだ画面（日の詳細）からも [AppTabs] に届くようにする。
class AppTabsScope extends InheritedNotifier<AppTabs> {
  const AppTabsScope({super.key, required AppTabs tabs, required super.child}) : super(notifier: tabs);

  static AppTabs of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppTabsScope>();
    assert(scope != null, 'AppTabsScope がない');
    return scope!.notifier!;
  }
}

/// 日の詳細などの画面から帯を押したとき: 積んだ画面を閉じて、そのタブを出す。
void goToTab(BuildContext context, AppTab tab) {
  final tabs = AppTabsScope.of(context);
  Navigator.of(context).popUntil((r) => r.isFirst);
  tabs.select(tab);
}

/// 下の操作の帯（モック `.tabbar`）。地は `#f0f2f5`・上に罫線・字 11px・今のタブは強調の色で太字。
/// 押せる領域は 44px 以上。
class AppTabBar extends StatelessWidget {
  const AppTabBar({super.key, required this.current, required this.onSelect});

  final AppTab current;
  final void Function(AppTab tab) onSelect;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Palette.paper,
        border: Border(top: BorderSide(color: Palette.rule)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: EdgeInsets.only(bottom: bottom),
            child: Row(children: [
              for (final tab in AppTab.values)
                Expanded(child: _TabItem(tab: tab, selected: tab == current, onTap: () => onSelect(tab))),
            ]),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({required this.tab, required this.selected, required this.onTap});

  final AppTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Palette.accent : Palette.muted;
    return Semantics(
      identifier: tab.identifier,
      label: tab.label,
      button: true,
      selected: selected,
      container: true,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 14),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              CustomPaint(size: const Size(22, 22), painter: _TabIconPainter(tab, color)),
              const SizedBox(height: 2),
              Text(
                tab.label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  height: 1.6,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  fontFamily: Palette.sans,
                  fontFamilyFallback: const ['Noto Sans JP', 'Yu Gothic', 'Meiryo', 'sans-serif'],
                  decoration: TextDecoration.none,
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// モックの SVG（24×24・線 1.6）と同じ形。
class _TabIconPainter extends CustomPainter {
  _TabIconPainter(this.tab, this.color);

  final AppTab tab;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.scale(s);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.butt;
    switch (tab) {
      case AppTab.month:
        canvas.drawRRect(RRect.fromLTRBR(3, 5, 21, 21, const Radius.circular(2)), p);
        canvas.drawLine(const Offset(3, 10), const Offset(21, 10), p);
        canvas.drawLine(const Offset(8, 3), const Offset(8, 7), p);
        canvas.drawLine(const Offset(16, 3), const Offset(16, 7), p);
      case AppTab.settings:
        canvas.drawCircle(const Offset(12, 12), 3, p);
        for (final l in const [
          [12.0, 2.0, 12.0, 5.0],
          [12.0, 19.0, 12.0, 22.0],
          [2.0, 12.0, 5.0, 12.0],
          [19.0, 12.0, 22.0, 12.0],
          [4.9, 4.9, 7.0, 7.0],
          [17.0, 17.0, 19.1, 19.1],
          [4.9, 19.1, 7.0, 17.0],
          [17.0, 7.0, 19.1, 4.9],
        ]) {
          canvas.drawLine(Offset(l[0], l[1]), Offset(l[2], l[3]), p);
        }
    }
  }

  @override
  bool shouldRepaint(_TabIconPainter old) => old.tab != tab || old.color != color;
}
