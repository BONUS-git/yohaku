import 'package:drift/drift.dart';

import '../domain/settings_repository.dart';
import 'app_database.dart';

/// `SettingsRepository` の drift の実装。値はすべて `Variable` で渡す。ログは出さない。
class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final AppDatabase _db;

  @override
  Future<String?> get(String key) async {
    final rows = await _db.customSelect(
      'SELECT value FROM settings WHERE key = ?',
      variables: [Variable<String>(key)],
    ).get();
    if (rows.isEmpty) return null;
    return rows.first.data['value'] as String?;
  }

  @override
  Future<void> set(String key, String value) async {
    checkSetting(key, value);
    await _db.customInsert(
      'INSERT INTO settings (key, value) VALUES (?, ?) '
      'ON CONFLICT(key) DO UPDATE SET value = excluded.value',
      variables: [Variable<String>(key), Variable<String>(value)],
    );
  }
}
