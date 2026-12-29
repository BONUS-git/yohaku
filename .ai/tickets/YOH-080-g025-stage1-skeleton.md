# YOH-080 G-025 段 1 の骨組みと準備・点検を作る
状態: done
M: M1
種類: 実装
担当: ジョブ
親: なし
依存: YOH-123

## 目的

`app/`（Flutter のプロジェクト）の骨組みを作り、`.ai/gaps.md` の G-025 の (a)〜(c)（`environment.md` の §1・§2・§5 の準備と点検）と、
G-024 の (a)（`security.md` の守りの自動の点検。ADR 0007・ADR 0008）を形にする。画面は作らない。YOH-033 の子。
TC-042・TC-043・TC-128・TC-129・TC-130・TC-131・TC-132 を受け持つ。

## 依存

- 前に要るもの: `roadmap.md` の「段 1 の子チケット」の表の、YOH-080 の行の「前に要るもの」が済んでいる。ジョブが `sh scripts/prepare.sh` を断られても止めず、秘書が動かす（ADR 0010）
- 設計文書: `architecture.md`・`security.md`（「部品を足すときの確かめ方」と「権限」を含む）・`environment.md`・
  ADR 0001・ADR 0004・ADR 0007・ADR 0008

## 受け持つ TC

TC-042・TC-043・TC-128・TC-129・TC-130・TC-131・TC-132（`.ai/tests/test-plan.md`。TC-128〜TC-132 は部品の受け入れ確認の表）

## 範囲

- 向き: `scripts/prepare.sh` の依存の置き場（`PUB_CACHE` の `.pub-cache/`）を最初に作るのは YOH-075 で、このチケットは YOH-075 が置いた `.pub-cache/` を前提に、`prepare.sh` にモデルの照らし合わせを足し（`.flutter-version` の版の SDK を `.flutter-sdk/` に用意するのは YOH-106 で、`check.sh` はあれば `.flutter-sdk/flutter/bin` を PATH の先頭に置く。`app/.flutter-version` を置くのは YOH-123 で、このチケットはそれを前提にする）、`pub get` を初めて動かすときの Flutter・Dart の設定と利用の統計の置き場を確かめる（G-025 の (a)）ので、YOH-075 はこのチケットの前に要り、このチケットを待たない
- `app/` の骨組み（Flutter のプロジェクト・両 OS のマニフェストと Info.plist・entitlements）と、
  アプリのデータのディレクトリを作るコード（`NSURLIsExcludedFromBackupKey` を付ける。ADR 0007・ADR 0008）。画面は作らない
- `flutter pub get` と `flutter test --no-pub` がジョブの `check.sh` の中で通ることを確かめ、`environment.md` §2 の
  「そのあと YOH-080 で確かめる」を、確かめた日と結果に書き直す（G-044）
- G-025 の (a) `scripts/prepare.sh`（モデルの照らし合わせと、`pub get` を初めて動かすときに
  ホームの下へ書く Flutter・Dart の設定と利用の統計の置き場をレポジトリの中に向けること）、(b) `.gitignore` の追加、(c) `scripts/check.sh` に `flutter test --no-pub`・モデルの
  SHA-256 の照らし合わせ・署名の鍵と `key.properties` がないことの点検を足す。(d) は秘書の CI の側の作業で、`.github/` を変えない
- モデルの扱い `[assumed]`: 行のない `app/assets/ocr/models.sha256` と、それを照らす点検（崩れた値・ファイルがない場合に失敗する
  テスト付き）を作る。OCR のモデルのファイルとその行は、FR-026 を作る YOH-034 が置く
- G-024 の (a): `scripts/check.sh` に、Android のリリース版のマージ済みのマニフェストと iOS の Info.plist・entitlements の点検と、
  アプリのデータのディレクトリに `NSURLIsExcludedFromBackupKey` を付ける MethodChannel の呼び出しの単体テストと、Swift の側の印の文字列の点検を足す
  （Swift の側の実機の動きは端末なしでは結合テストにできないので、TC-099 の手の確認・YOH-086 が確かめる `[assumed]`）。点検が崩れた入力で失敗することも
  テストで確かめる（TC-042・TC-043）。G-024 の (b) の両 OS の手の確かめは、カメラの取り込み（段 2）のあとで YOH-035 が受け持つ
- 依存を足すときは `scripts/prepare.sh` とマニフェストを更新する（ロックファイルは秘書が作る）
- `app/` を作る変更は、既にある `app/ios/Runner/Info.plist` の申告と `PrivacyInfo.xcprivacy` を残し、後者を `project.pbxproj` の Runner の資源に入れる。
  分けると TC-102 で `check.sh` が落ちるので、YOH-165 の範囲も同じ変更で入れて、YOH-165 も done にする
- `flutter test` は 127.0.0.1 のサーバーを立てる。秘書の確かめは、このレポジトリでは localhost だけを許してある（外への通信は止まったまま）

## 受け入れ確認

- TC-042・TC-043 が `sh scripts/check.sh` から自動で動いて通る
- `environment.md` の守り（Flutter SDK がなければ `check.sh` が黙って飛ばさず失敗する・モデルの SHA-256 が合わなければ失敗する・
  署名の鍵と `key.properties` がレポジトリにない）が `scripts/check.sh` で確かめられている（G-025 の (a)〜(c)）
- マニフェストと Info.plist の守り（ADR 0008・NFR-004・NFR-005・NFR-008）が TC-042・TC-043 で `scripts/check.sh` から自動で
  確かめられている: Android のリリース版のマージ済みのマニフェストの権限が `READ_CALENDAR` だけで、`android:allowBackup="false"` と
  cloud-backup と device-transfer をどちらも外す `dataExtractionRules` がある。iOS の Info.plist に `NSAppTransportSecurity` がなく、
  使う理由の文が `NSCameraUsageDescription`・`NSCalendarsFullAccessUsageDescription` だけで、entitlements に通信の項目がない。
  崩した偽のマニフェストと Info.plist では点検が失敗する
- アプリのデータのディレクトリを作るコードが `NSURLIsExcludedFromBackupKey` を付ける MethodChannel の呼び出しをすることが、TC-043 の単体テストで、
  Swift の側が印を付けるコードを持つことが TC-043 の点検で確かめられている。Swift の側の実機の動きは TC-099 の手の確認（YOH-086）が確かめる
  （ADR 0007・ADR 0008）
- `.ai/environment.md` §2 に、ジョブの中で `flutter pub get` の再実行と `flutter test --no-pub` が通ったことが、確かめた日と結果とともに書かれている（G-044）
- `sh scripts/check.sh` が `flutter test --no-pub` を含めて通る
