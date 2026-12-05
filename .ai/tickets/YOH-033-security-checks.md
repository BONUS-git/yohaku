# YOH-033 G-024 security.md の守りを点検と手の確かめにする
状態: open
M: M1
種類: 実装

## 目的

YOH-025 の子。`security.md` の守り（権限・通信しないこと・バックアップから外すこと）を、`gaps.md` の G-024 の (a) の
自動の点検と (b) の手の確かめにする（ADR 0007・ADR 0008・NFR-004・NFR-005・NFR-006・NFR-008）。

## 依存

- (a) は段 1（YOH-031）で `app/` ができてから。(b) は段 2（YOH-032）でカメラの取り込みができてから
- YOH-027（G-024 の TC）が done であること

## 範囲

- (a) `scripts/check.sh` に自動の点検を足す
  - Android のリリース版のマージ済みのマニフェストに `INTERNET`・`ACCESS_NETWORK_STATE`・`CAMERA`・`READ_MEDIA_IMAGES`・
    `READ_EXTERNAL_STORAGE`・`WRITE_CALENDAR`・`POST_NOTIFICATIONS` がなく、権限は `READ_CALENDAR` だけであること。
    `android:allowBackup="false"` と `dataExtractionRules`（cloud-backup と device-transfer をどちらも外す）があること
  - iOS の Info.plist に ATS の例外（`NSAppTransportSecurity`）と通信の entitlement がなく、使う理由の文は
    `NSCameraUsageDescription`・`NSCalendarsFullAccessUsageDescription` だけであること。アプリのデータのディレクトリを作るコードが
    `NSURLIsExcludedFromBackupKey` を付けること
- (b) カメラの権限を断ったときと OS の設定で取り消したときに、写真からの選択と手入力が使えることを両 OS の実機で手で確かめ、
  `report.md` の「動作確認」に記録する
- 点検を足したら、`gaps.md` の G-024 を「決定」にし、決めた先にこのチケットと TC の番号を書く

## 受け持つ TC

TC-029・TC-030・TC-031

## 受け入れ確認

- TC-029・TC-030 の点検が `scripts/check.sh` から動き、守りを外したマニフェスト・Info.plist で失敗することをテストで確かめる
- TC-031（手）の結果が `report.md` の「動作確認」に iOS と Android の両方ある
- `gaps.md` の G-024 の仕分けが「決定」である
- `sh scripts/check.sh` が通る
