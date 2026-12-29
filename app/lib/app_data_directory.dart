import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// アプリのデータのディレクトリを作るコード（ADR 0007・ADR 0008・TC-043）。
///
/// iOS では、作ったあとに MethodChannel `yohaku/app_data` で Swift を呼び、
/// `NSURLIsExcludedFromBackupKey`（`isExcludedFromBackup = true`）を付ける。
/// OS のバックアップや端末間の移行にデータを入れないため。付けられなかったら失敗を呼び出し元に返す
/// （黙って続けない）。Android は `allowBackup="false"` と `dataExtractionRules` で外すので、何もしない。
class AppDataDirectory {
  AppDataDirectory({
    MethodChannel channel = const MethodChannel(channelName),
    TargetPlatform? platform,
  })  : _channel = channel,
        _platform = platform;

  static const String channelName = 'yohaku/app_data';
  static const String excludeMethod = 'excludeFromBackup';

  final MethodChannel _channel;
  final TargetPlatform? _platform;

  /// [dir] を（なければ親ごと）作り、iOS ならバックアップから外す印を付けて返す。何度呼んでも同じ。
  Future<Directory> ensure(Directory dir) async {
    await dir.create(recursive: true);
    if ((_platform ?? defaultTargetPlatform) == TargetPlatform.iOS) {
      await _channel.invokeMethod<void>(excludeMethod, dir.path);
    }
    return dir;
  }
}
