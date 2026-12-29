import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/app_data_directory.dart';

// TC-043: アプリのデータのディレクトリを作るコードが NSURLIsExcludedFromBackupKey を付ける（ADR 0007・ADR 0008）。
// 偽物の MethodChannel の受け口で、Swift への呼び出しを記録する。ネットワークなし。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;
  late List<MethodCall> calls;
  Object? failWith;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('yohaku_tc043_');
    calls = [];
    failWith = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel(AppDataDirectory.channelName), (call) async {
      calls.add(call);
      if (failWith != null) {
        throw PlatformException(code: 'exclude_failed');
      }
      return null;
    });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel(AppDataDirectory.channelName), null);
    await tmp.delete(recursive: true);
  });

  test('TC-043 iOS: ディレクトリを作り、そのパスにバックアップから外す印を付ける', () async {
    final target = Directory('${tmp.path}/a/b/data');
    final dir = await AppDataDirectory(platform: TargetPlatform.iOS).ensure(target);
    expect(await dir.exists(), isTrue);
    expect(calls.length, 1);
    expect(calls.single.method, AppDataDirectory.excludeMethod);
    expect(calls.single.arguments, target.path);
  });

  test('TC-043 iOS: すでにあるディレクトリにも、呼ぶたびに印を付け直す', () async {
    final target = Directory('${tmp.path}/data');
    final d = AppDataDirectory(platform: TargetPlatform.iOS);
    await d.ensure(target);
    await d.ensure(target);
    expect(calls.length, 2);
    expect(calls.every((c) => c.arguments == target.path), isTrue);
  });

  test('TC-043 iOS: 印を付けられなかったら黙って続けず、失敗を返す', () async {
    failWith = 'fail';
    final target = Directory('${tmp.path}/data');
    await expectLater(
      AppDataDirectory(platform: TargetPlatform.iOS).ensure(target),
      throwsA(isA<PlatformException>()),
    );
  });

  test('TC-043 Android: ディレクトリは作るが、iOS の印の呼び出しはしない', () async {
    final target = Directory('${tmp.path}/data');
    final dir = await AppDataDirectory(platform: TargetPlatform.android).ensure(target);
    expect(await dir.exists(), isTrue);
    expect(calls, isEmpty);
  });
}
