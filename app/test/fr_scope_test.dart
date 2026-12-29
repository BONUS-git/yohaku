import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/ui/app_screens.dart';

import 'support/app_harness.dart';
import 'support/fake_clock.dart';
import 'support/memory_entry_repository.dart';
import 'support/memory_settings_repository.dart';
import 'support/semantics_probe.dart';

// TC-108: 画面と設定の項目が FR にあるものだけ（REQ-022）。許す一覧は文書の表から作る（ネットワークなし）。
// テストは `app/` で動く。文書は `../.ai/`。

final _frPattern = RegExp(r'FR-\d{3}');

String _doc(String path) => File('../.ai/$path').readAsStringSync();

/// `design/notes.md` の画面の表: ファイル → 見せる FR。
Map<String, Set<String>> screenTable(String notes) {
  final row = RegExp(r'^\|[^|]*\|\s*`([\w-]+\.html)`\s*\|[^|]*\|([^|]*)\|\s*$', multiLine: true);
  return {
    for (final m in row.allMatches(notes)) m.group(1)!: {for (final f in _frPattern.allMatches(m.group(2)!)) f.group(0)!},
  };
}

/// `requirements.md` の FR の一覧。
Set<String> frList(String requirements) =>
    {for (final m in RegExp(r'^\| (FR-\d{3}) \|', multiLine: true).allMatches(requirements)) m.group(1)!};

/// `db.md` の `settings` の表: 鍵 → FR。
Map<String, String> settingsTable(String db) {
  final start = db.indexOf('### `settings`（設定）');
  final end = db.indexOf('\n##', start + 1);
  final section = db.substring(start, end < 0 ? db.length : end);
  final row = RegExp(r'^\| `(\w+)` \|[^|]*\| (FR-\d{3}) \|\s*$', multiLine: true);
  return {for (final m in row.allMatches(section)) m.group(1)!: m.group(2)!};
}

/// 表にない・FR にない画面や項目の理由の一覧（空なら FR にあるものだけ）。
List<String> problems(
  List<AppScreenInfo> screens,
  List<SettingsItemInfo> items, {
  required Map<String, Set<String>> table,
  required Set<String> frs,
  required Map<String, String> settingsKeys,
}) {
  final out = <String>[];
  for (final s in screens) {
    final shown = table[s.mockFile];
    if (shown == null) {
      out.add('画面 ${s.identifier}: 画面の表に ${s.mockFile} の行がない');
    } else if (shown.isEmpty || !shown.every(frs.contains)) {
      out.add('画面 ${s.identifier}: 見せる FR が FR の一覧にない');
    }
  }
  final settingsShown = table['settings.html'] ?? const <String>{};
  for (final i in items) {
    if (settingsKeys[i.key] != i.fr) out.add('項目 ${i.identifier}: settings の表に ${i.key}（${i.fr}）がない');
    if (!frs.contains(i.fr)) out.add('項目 ${i.identifier}: ${i.fr} が FR の一覧にない');
    if (!settingsShown.contains(i.fr)) out.add('項目 ${i.identifier}: 設定の画面が ${i.fr} を見せる行になっていない');
  }
  return out;
}

void main() {
  final notes = _doc('design/notes.md');
  final table = screenTable(notes);
  final frs = frList(_doc('requirements.md'));
  final keys = settingsTable(_doc('db.md'));

  test('TC-108 文書の表が読めている（空の表で通らない）', () {
    expect(table.keys, containsAll(['index.html', 'day.html', 'entry.html', 'settings.html']));
    expect(frs, containsAll(['FR-005', 'FR-032']));
    expect(keys['week_start'], 'FR-032');
    expect(keys.length, greaterThanOrEqualTo(3));
  });

  test('TC-108 アプリの画面と設定の項目は、画面の表・FR の一覧・settings の表にあるものだけ', () {
    expect(problems(appScreens, settingsItems, table: table, frs: frs, settingsKeys: keys), isEmpty);
  });

  test('TC-108 FR にない画面や項目を足した偽の一覧では失敗する', () {
    List<String> check(List<AppScreenInfo> s, List<SettingsItemInfo> i) =>
        problems(s, i, table: table, frs: frs, settingsKeys: keys);
    expect(check([...appScreens, const AppScreenInfo('map-screen', 'map.html')], settingsItems), isNotEmpty);
    expect(check(appScreens, [...settingsItems, const SettingsItemInfo('settings-theme', 'theme', 'FR-032')]), isNotEmpty);
    expect(check(appScreens, [...settingsItems, const SettingsItemInfo('settings-x', 'week_start', 'FR-999')]), isNotEmpty);
    // 表にある画面でも、FR の一覧にない FR を見せる行なら失敗する
    final fake = {...table, 'index.html': {'FR-999'}};
    expect(problems(appScreens, settingsItems, table: fake, frs: frs, settingsKeys: keys), isNotEmpty);
  });

  test('TC-108 ui/ の *-screen の目印は、アプリの画面の一覧と同じ', () {
    final found = <String>{};
    for (final f in Directory('lib/ui').listSync().whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      for (final m in RegExp(r"identifier:\s*'([a-z]+-screen)'").allMatches(f.readAsStringSync())) {
        found.add(m.group(1)!);
      }
    }
    expect(found, {for (final s in appScreens) s.identifier});
  });

  testWidgets('TC-108 設定の画面に出ている項目は、設定の項目の一覧と同じ', (tester) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(480, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildApp(MemoryEntryRepository(), FakeClock(testToday), settings: MemorySettingsRepository()));
    await tester.pump();
    await tester.tap(find.bySemanticsIdentifier('tab-settings'));
    for (var i = 0; i < 4; i++) {
      await tester.pump();
    }

    // 項目は `settings-<名前>`。画面の根と保存の失敗の表示は項目ではない
    const notItems = {'settings-screen', 'settings-save-failed'};
    final shown = semanticsIdentifiers(tester).where((i) => i.startsWith('settings-') && !notItems.contains(i)).toSet();
    expect(shown, {for (final i in settingsItems) i.identifier});
    expect(find.bySemanticsIdentifier('settings-screen'), findsOneWidget);
    handle.dispose();
  });
}
