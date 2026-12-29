import 'package:yohaku/domain/clock.dart';
import 'package:yohaku/domain/entry_repository.dart';
import 'package:yohaku/main.dart';
import 'package:yohaku/usecase/delete_entry.dart';
import 'package:yohaku/usecase/edit_entry.dart';
import 'package:yohaku/usecase/save_manual_entry.dart';
import 'package:yohaku/usecase/show_day.dart';
import 'package:yohaku/usecase/show_month.dart';

/// テスト用: 操作をそろえたルートの部品。
YohakuApp buildApp(EntryRepository repo, Clock clock) => YohakuApp(
      showMonth: ShowMonth(repo, clock),
      showDay: ShowDay(repo, clock),
      saveManualEntry: SaveManualEntry(repo, clock),
      editEntry: EditEntry(repo),
      deleteEntry: DeleteEntry(repo),
    );
