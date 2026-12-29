import 'package:flutter/widgets.dart';

import '../usecase/delete_entry.dart';
import '../usecase/edit_entry.dart';
import '../usecase/save_manual_entry.dart';
import '../usecase/show_day.dart';
import '../usecase/show_month.dart';
import '../usecase/week_start_setting.dart';
import 'app_tabs.dart';
import 'month_screen.dart';
import 'settings_screen.dart';

/// 最初の画面: 月表示と設定を切り替えて持ち、下に操作の帯を置く。
/// 切り替えても、見ていた月と設定の画面の状態を残す。月表示に戻ったら出し直す（設定を反映するため）。
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.showMonth,
    required this.showDay,
    required this.saveManualEntry,
    required this.editEntry,
    required this.deleteEntry,
    required this.weekStartSetting,
  });

  final ShowMonth showMonth;
  final ShowDay showDay;
  final SaveManualEntry saveManualEntry;
  final EditEntry editEntry;
  final DeleteEntry deleteEntry;
  final WeekStartSetting weekStartSetting;

  @override
  Widget build(BuildContext context) {
    final tabs = AppTabsScope.of(context);
    final current = tabs.current;
    return Column(children: [
      Expanded(
        child: IndexedStack(
          index: current.index,
          children: [
            MonthScreen(
              showMonth: showMonth,
              showDay: showDay,
              saveManualEntry: saveManualEntry,
              editEntry: editEntry,
              deleteEntry: deleteEntry,
              active: current == AppTab.month,
            ),
            SettingsScreen(weekStart: weekStartSetting),
          ],
        ),
      ),
      AppTabBar(current: current, onSelect: tabs.select),
    ]);
  }
}
