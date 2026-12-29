import 'package:flutter/widgets.dart';

import 'app_data_directory.dart';
import 'data/app_database.dart';
import 'data/drift_entry_repository.dart';
import 'data/drift_settings_repository.dart';
import 'platform/system_clock.dart';
import 'ui/app_shell.dart';
import 'ui/app_tabs.dart';
import 'ui/palette.dart';
import 'usecase/delete_entry.dart';
import 'usecase/edit_entry.dart';
import 'usecase/save_manual_entry.dart';
import 'usecase/show_day.dart';
import 'usecase/show_month.dart';
import 'usecase/week_start_setting.dart';

/// 起動: データの置き場所 → DB を開く → 月表示。開けなかったら短い 1 行だけ出す（ログは出さない）。
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final appData = AppDataDirectory();
    final dir = await appData.locate();
    final db = await openAppDatabase(appData, dir);
    final repo = DriftEntryRepository(db);
    final settings = DriftSettingsRepository(db);
    const clock = SystemClock();
    runApp(YohakuApp(
      weekStartSetting: WeekStartSetting(settings),
      showMonth: ShowMonth(repo, clock, settings),
      showDay: ShowDay(repo, clock),
      saveManualEntry: SaveManualEntry(repo, clock),
      editEntry: EditEntry(repo),
      deleteEntry: DeleteEntry(repo),
    ));
  } catch (_) {
    runApp(const _StartupFailure());
  }
}

/// ルートの部品。画面の部品には作るときから Semantics の identifier を付ける（仮想端末の流れが押す目印）。
class YohakuApp extends StatefulWidget {
  const YohakuApp({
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
  State<YohakuApp> createState() => _YohakuAppState();
}

class _YohakuAppState extends State<YohakuApp> {
  final AppTabs _tabs = AppTabs();

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: Palette.accent,
      debugShowCheckedModeBanner: false,
      // 画面の移りは 0 秒 [assumed]
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (context, animation, secondary) => builder(context),
      ),
      home: AppShell(
        showMonth: widget.showMonth,
        showDay: widget.showDay,
        saveManualEntry: widget.saveManualEntry,
        editEntry: widget.editEntry,
        deleteEntry: widget.deleteEntry,
        weekStartSetting: widget.weekStartSetting,
      ),
      // 積んだ画面（日の詳細）からもタブの状態に届くよう、Navigator の上に置く
      builder: (context, child) => AppTabsScope(
        tabs: _tabs,
        child: Semantics(
          identifier: 'app-root',
          container: true,
          child: child,
        ),
      ),
    );
  }
}

class _StartupFailure extends StatelessWidget {
  const _StartupFailure();

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: Palette.paper,
        child: Center(
          child: Text(
            'データを開けませんでした。',
            style: TextStyle(color: Palette.ink, fontSize: 16, decoration: TextDecoration.none),
          ),
        ),
      ),
    );
  }
}
