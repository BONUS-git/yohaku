import 'package:yohaku/domain/clock.dart';
import 'package:yohaku/domain/entry_repository.dart';
import 'package:yohaku/domain/settings_repository.dart';
import 'package:yohaku/main.dart';
import 'package:yohaku/usecase/delete_entry.dart';
import 'package:yohaku/usecase/edit_entry.dart';
import 'package:yohaku/usecase/save_manual_entry.dart';
import 'package:yohaku/usecase/show_day.dart';
import 'package:yohaku/usecase/show_month.dart';
import 'package:yohaku/usecase/week_start_setting.dart';

import 'memory_settings_repository.dart';

/// テスト用: 操作をそろえたルートの部品。設定の保存先を渡さなければ、空のメモリ上のものを使う。
YohakuApp buildApp(EntryRepository repo, Clock clock, {SettingsRepository? settings}) {
  final s = settings ?? MemorySettingsRepository();
  return YohakuApp(
    showMonth: ShowMonth(repo, clock, s),
    showDay: ShowDay(repo, clock),
    saveManualEntry: SaveManualEntry(repo, clock),
    editEntry: EditEntry(repo),
    deleteEntry: DeleteEntry(repo),
    weekStartSetting: WeekStartSetting(s),
  );
}
