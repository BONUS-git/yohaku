import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/app_data_directory.dart';
import 'package:yohaku/data/app_database.dart';

// TC-133: DB を開く関数は、AppDataDirectory.ensure が返したディレクトリの下に yohaku.sqlite を作り、
// ほかの場所には作らない（OS のバックアップから外す印を付けるため。ADR 0008）。ネットワークなし。

/// ensure が、頼まれたのとは別のディレクトリを返す偽物。
class _RedirectingAppData extends AppDataDirectory {
  _RedirectingAppData(this.returned);

  final Directory returned;
  Directory? requested;

  @override
  Future<Directory> ensure(Directory dir) async {
    requested = dir;
    await returned.create(recursive: true);
    return returned;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('yohaku_tc133_');
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel(AppDataDirectory.channelName), null);
    await tmp.delete(recursive: true);
  });

  Future<void> touch(AppDatabase db) async {
    await db.customSelect('SELECT COUNT(*) AS c FROM entries').get();
    await db.close();
  }

  test('TC-133 DB は ensure が返したディレクトリの下にでき、頼んだディレクトリやほかの場所にはできない', () async {
    final returned = Directory('${tmp.path}/returned');
    final requested = Directory('${tmp.path}/requested');
    final fake = _RedirectingAppData(returned);

    await touch(await openAppDatabase(fake, requested));

    expect(fake.requested?.path, requested.path);
    expect(File('${returned.path}/$dbFileName').existsSync(), isTrue);
    expect(requested.existsSync(), isFalse);
    // 一時領域の下には、返されたディレクトリのほかに何もできていない
    final names = tmp.listSync().map((e) => e.uri.pathSegments.where((s) => s.isNotEmpty).last).toList();
    expect(names, ['returned']);
  });

  test('TC-133 iOS: DB を作る前に、バックアップから外す印の呼び出しがある', () async {
    final dataDir = Directory('${tmp.path}/data');
    final dbPath = '${dataDir.path}/$dbFileName';
    final calls = <MethodCall>[];
    var dbExistedAtMark = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel(AppDataDirectory.channelName), (call) async {
      calls.add(call);
      dbExistedAtMark = File(dbPath).existsSync();
      return null;
    });

    await touch(await openAppDatabase(AppDataDirectory(platform: TargetPlatform.iOS), dataDir));

    expect(calls, hasLength(1));
    expect(calls.single.method, AppDataDirectory.excludeMethod);
    expect(calls.single.arguments, dataDir.path);
    expect(dbExistedAtMark, isFalse);
    expect(File(dbPath).existsSync(), isTrue);
  });

  test('TC-133 iOS: 印を付けられなかったら DB を作らず、失敗を返す', () async {
    final dataDir = Directory('${tmp.path}/data');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel(AppDataDirectory.channelName), (call) async {
      throw PlatformException(code: 'exclude_failed');
    });

    await expectLater(
      openAppDatabase(AppDataDirectory(platform: TargetPlatform.iOS), dataDir),
      throwsA(isA<PlatformException>()),
    );
    expect(File('${dataDir.path}/$dbFileName').existsSync(), isFalse);
  });
}
