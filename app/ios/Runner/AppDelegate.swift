import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    registerAppDataChannel(engineBridge.pluginRegistry)
  }

  // アプリのデータのディレクトリを OS のバックアップから外す（ADR 0007・ADR 0008・TC-043）。
  // Dart の AppDataDirectory が、ディレクトリを作ったあとにこの呼び出しで印を付ける。
  private func registerAppDataChannel(_ registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "yohaku/app_data") else { return }
    let channel = FlutterMethodChannel(name: "yohaku/app_data", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      if call.method == "dataDirectory" {
        // データの置き場所は Application Support（Dart の AppDataDirectory.locate）
        if let url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
          result(url.path)
        } else {
          result(FlutterError(code: "no_data_dir", message: "data directory unavailable", details: nil))
        }
        return
      }
      guard call.method == "excludeFromBackup", let path = call.arguments as? String else {
        result(FlutterMethodNotImplemented)
        return
      }
      var url = URL(fileURLWithPath: path)
      var values = URLResourceValues()
      values.isExcludedFromBackup = true  // NSURLIsExcludedFromBackupKey
      do {
        try url.setResourceValues(values)
        result(nil)
      } catch {
        result(FlutterError(code: "exclude_failed", message: "backup exclusion failed", details: nil))
      }
    }
  }
}
