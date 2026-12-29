import 'package:yohaku/domain/settings_repository.dart';

/// 画面のテスト用のメモリ上の `SettingsRepository`。呼んだ回数を数え、[failSet] で保存を失敗させる。
/// 書く前の確かめ（`checkSetting`）は本物と同じに通す。
class MemorySettingsRepository implements SettingsRepository {
  final Map<String, String> values = {};
  int sets = 0;
  bool failSet = false;

  /// 空にすると、保存の途中のまま止められる（2 回目の押下のテスト）。
  Future<void>? holdSet;

  @override
  Future<String?> get(String key) async => values[key];

  @override
  Future<void> set(String key, String value) async {
    checkSetting(key, value);
    sets++;
    if (holdSet != null) await holdSet;
    if (failSet) throw StateError('保存できない（テスト用）');
    values[key] = value;
  }
}
