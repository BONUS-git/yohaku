# YOH-181 iOS のアーカイブの審査の警告を見て記録する
状態: open
M: M1
種類: 実機の確認
担当: マスター

## 目的

同梱の SQLite（`sqlite3` 3.9.4）に `PrivacyInfo.xcprivacy` がないことで、iOS のアーカイブの検証・アップロードに
プライバシーマニフェストの警告が出るかを見る。警告の確かめは、アカウントと外部のサービスが要るので、
ジョブはせずマスターがする（`.ai/gaps.md` の G-072 の残り）。

## 依存

- 前に要るもの: YOH-179 が done。YOH-086 の実機の確かめより前に済ませる

## 範囲

- マスターがするもの `[assumed]`:
  - iOS のアーカイブを作り、App Store Connect への検証（またはアップロード）で、プライバシーマニフェストの警告の有無を見る
  - DiskSpace（`statfs`・`fstatfs`。同梱の SQLite の `SQLITE_ENABLE_LOCKING_STYLE` が 1 のとき入る）の申告漏れの警告（ITMS-91053 など）の有無を見て、`report.md` の「動作確認」に書く
  - 警告があれば、その文面と、足りない申告を `report.md` の「動作確認」に書く。DiskSpace の警告なら、申告ではなく、ビルドの定義で `SQLITE_ENABLE_LOCKING_STYLE=0` にして `statfs`・`fstatfs` を外す直しをあとの変更で出す（`.ai/adr/0018-host-tests-use-system-sqlite.md`）
  - 確かめた日・Xcode の版・結果を `report.md` の「動作確認」に書く
- ジョブが作るもの: なし（警告があれば、そのあとの変更で `PrivacyInfo.xcprivacy` と TC-102 を直す）

## 受け入れ確認

- 警告の有無（DiskSpace の申告漏れを含む）が `report.md` の「動作確認」にある
