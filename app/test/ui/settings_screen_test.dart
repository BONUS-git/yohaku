import 'dart:async';
import 'dart:io';
import 'dart:typed_data' show ByteData;
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_clock.dart';
import '../support/memory_entry_repository.dart';
import '../support/memory_settings_repository.dart';
import '../support/semantics_probe.dart';

// 設定の画面（週の始まり）と下の操作の帯（ネットワークなし）。今日は FakeClock の 2026-12-15（火）。
// 保存先はメモリ上の偽物。

/// TC-107 の語の一覧 `[assumed]`（`test-plan.md`）。
const bannedWords = ['連携', 'ログイン', 'サインイン', 'アカウント', '同期', '銀行', 'API'];

List<String> bannedHits(Iterable<String> texts) =>
    [for (final t in texts) for (final w in bannedWords) if (t.contains(w)) '$w: $t'];

void main() {
  late MemoryEntryRepository repo;
  late MemorySettingsRepository settings;
  late FakeClock clock;

  setUp(() {
    repo = MemoryEntryRepository();
    settings = MemorySettingsRepository();
    clock = FakeClock(testToday);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(480, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildApp(repo, clock, settings: settings));
    await tester.pump();
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump();
    }
  }

  Future<void> tapId(WidgetTester tester, String id) async {
    await tester.tap(find.bySemanticsIdentifier(id));
    await settle(tester);
  }

  bool checked(WidgetTester tester, String id) =>
      tester.getSemantics(find.bySemanticsIdentifier(id)).getSemanticsData().flagsCollection.isChecked ==
      CheckedState.isTrue;

  double x(WidgetTester tester, String text) => tester.getTopLeft(find.text(text)).dx;

  /// 月表示の曜日の列の左端に来ている曜日の字。
  String leftmostWeekday(WidgetTester tester) {
    const labels = ['日', '月', '火', '水', '木', '金', '土'];
    return labels.reduce((a, b) => x(tester, a) <= x(tester, b) ? a : b);
  }

  testWidgets('TC-024 設定で月曜を選ぶと月表示の左端が月曜になり、前と次の月も月曜から。開き直しても月曜のまま', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    expect(leftmostWeekday(tester), '日'); // 行がなければ日曜から

    await tapId(tester, 'tab-settings');
    expect(find.bySemanticsIdentifier('settings-screen'), findsOneWidget);
    expect(checked(tester, 'week-start-sunday'), isTrue);
    expect(checked(tester, 'week-start-monday'), isFalse);
    await tapId(tester, 'week-start-monday');
    expect(checked(tester, 'week-start-monday'), isTrue);
    expect(settings.values['week_start'], 'monday');

    await tapId(tester, 'tab-month');
    expect(find.bySemanticsIdentifier('month-screen'), findsOneWidget);
    expect(leftmostWeekday(tester), '月');
    expect(x(tester, '日'), greaterThan(x(tester, '土'))); // 日曜は右端

    await tapId(tester, 'month-prev');
    expect(find.text('2026年11月'), findsOneWidget);
    expect(leftmostWeekday(tester), '月');
    await tapId(tester, 'month-next');
    await tapId(tester, 'month-next');
    expect(find.text('2027年1月'), findsOneWidget);
    expect(leftmostWeekday(tester), '月');

    // アプリを開き直す（同じ保存先）
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpApp(tester);
    expect(leftmostWeekday(tester), '月');
    await tapId(tester, 'tab-settings');
    expect(checked(tester, 'week-start-monday'), isTrue);

    // 日曜に戻すと、月表示も日曜から
    await tapId(tester, 'week-start-sunday');
    await tapId(tester, 'tab-month');
    expect(leftmostWeekday(tester), '日');
    handle.dispose();
  });

  testWidgets('TC-107 設定の画面と帯の文字・ラベルに、外のサービスとつなぐ語がなく、タブはアプリの中の画面に行く', (tester) async {
    final handle = tester.ensureSemantics();
    final channels = <String>[];
    tester.binding.defaultBinaryMessenger.allMessagesHandler = (channel, handler, message) {
      channels.add(channel);
      return handler?.call(message) ?? Future<ByteData?>.value(null);
    };
    addTearDown(() => tester.binding.defaultBinaryMessenger.allMessagesHandler = null);
    await pumpApp(tester);

    await tapId(tester, 'tab-settings');
    final texts = screenTexts(tester);
    expect(texts, containsAll(['設定', '週の始まり', '日曜', '月曜', 'カレンダー']));
    expect(bannedHits(texts), isEmpty);

    // タブは 2 つだけで、どちらもアプリの中の画面に行く（外のブラウザ・外のアプリへ出ない）
    final tabs = semanticsIdentifiers(tester).where((i) => i.startsWith('tab-')).toSet();
    expect(tabs, {'tab-month', 'tab-settings'});
    await tapId(tester, 'tab-month');
    expect(find.bySemanticsIdentifier('month-screen'), findsOneWidget);
    expect(find.bySemanticsIdentifier('settings-screen'), findsNothing);
    expect(bannedHits(screenTexts(tester)), isEmpty);
    await tapId(tester, 'tab-settings');
    expect(find.bySemanticsIdentifier('settings-screen'), findsOneWidget);

    // 端末への呼び出し（プラグインのチャンネル）は、フレームワークの `flutter/` のものだけ
    expect(channels.where((c) => !c.startsWith('flutter/')), isEmpty);
    handle.dispose();
  });

  test('TC-107 語の点検は、つなぐ文を拾える（何も拾わず通ることがない）', () {
    expect(bannedHits(['銀行のアカウントにログインする']), hasLength(3));
    for (final w in bannedWords) {
      expect(bannedHits(['x${w}y']), hasLength(1), reason: w);
    }
    expect(bannedHits(['週の始まり', '日曜', '月曜', 'カレンダー', '設定']), isEmpty);
  });

  testWidgets('TC-141 設定の画面と帯の目印がそろい、押せる領域は 44px 以上', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    await tapId(tester, 'tab-settings');

    final ids = semanticsIdentifiers(tester);
    for (final k in [
      'app-root',
      'settings-screen',
      'settings-week-start',
      'week-start-sunday',
      'week-start-monday',
      'tab-month',
      'tab-settings',
    ]) {
      expect(ids, contains(k), reason: k);
    }
    expect(ids, isNot(contains('settings-save-failed'))); // 失敗のときだけ
    for (final k in ['week-start-sunday', 'week-start-monday', 'tab-month', 'tab-settings']) {
      final size = tester.getSize(find.bySemanticsIdentifier(k));
      expect(size.height, greaterThanOrEqualTo(44), reason: k);
      expect(size.width, greaterThanOrEqualTo(44), reason: k);
    }
    // 今のタブは選んだ印
    expect(
      tester.getSemantics(find.bySemanticsIdentifier('tab-settings')).getSemanticsData().flagsCollection.isSelected,
      Tristate.isTrue,
    );
    handle.dispose();
  });

  testWidgets('TC-141 保存が失敗したら元の選びに戻って理由が出て、選び直すと消える', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    await tapId(tester, 'tab-settings');

    settings.failSet = true;
    await tapId(tester, 'week-start-monday');
    expect(settings.sets, 1);
    expect(checked(tester, 'week-start-sunday'), isTrue); // 元に戻る
    expect(checked(tester, 'week-start-monday'), isFalse);
    expect(find.bySemanticsIdentifier('settings-save-failed'), findsOneWidget);
    expect(find.text('保存できませんでした。'), findsOneWidget);
    expect(settings.values, isEmpty);

    settings.failSet = false;
    await tapId(tester, 'week-start-monday');
    expect(find.bySemanticsIdentifier('settings-save-failed'), findsNothing);
    expect(checked(tester, 'week-start-monday'), isTrue);
    expect(settings.values['week_start'], 'monday');
    handle.dispose();
  });

  testWidgets('TC-141 保存の途中の 2 回目の押下は受けない', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    await tapId(tester, 'tab-settings');

    final hold = Completer<void>();
    settings.holdSet = hold.future;
    await tapId(tester, 'week-start-monday');
    await tapId(tester, 'week-start-sunday'); // 保存の途中
    expect(settings.sets, 1);
    expect(checked(tester, 'week-start-monday'), isTrue);

    hold.complete();
    await settle(tester);
    expect(settings.values['week_start'], 'monday');
    expect(settings.sets, 1);
    handle.dispose();
  });

  test('TC-141 設定の画面・帯・切り替えのコードに、保存先や DB の文字列がない', () {
    for (final f in ['settings_screen', 'app_tabs', 'app_shell']) {
      final src = File('lib/ui/$f.dart').readAsStringSync();
      for (final word in ['SettingsRepository', 'data/', 'drift', 'customSelect', 'AppDatabase']) {
        expect(src.contains(word), isFalse, reason: '$f に $word');
      }
    }
  });
}
