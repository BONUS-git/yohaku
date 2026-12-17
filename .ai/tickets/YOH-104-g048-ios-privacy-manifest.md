# YOH-104 G-048 iOS のプライバシーマニフェストを置く
状態: open
M: M1
種類: 実装
担当: ジョブ

## 目的

`security.md` の「ストアの審査の申告」の決めどおり、`app/ios/Runner/PrivacyInfo.xcprivacy` を置き、その形を `scripts/check.sh` で
確かめる。YOH-102 が決めた中身を作る実装のチケット。

## 依存

- 前に要るもの: `roadmap.md` の「準備書の審査の行を作るチケット」の表の、YOH-104 の行の「前に要るもの」が done
- 設計文書: `security.md` の「ストアの審査の申告」・「部品を足すときの確かめ方」
- 理由が要る API の種類は、アプリ自身のコードが使うものを実装のときにコードを読んで決める（段 1〜4 が終わったあとに出す理由）

## 受け持つ TC

TC-102・TC-103（`.ai/tests/test-plan.md`）

## 範囲

ジョブが作るもの（TC-102）:

- `app/ios/Runner/PrivacyInfo.xcprivacy`: 追跡しない（`NSPrivacyTracking` が false）・追跡の宛先なし・集めるデータなし。
  理由が要る API は、アプリ自身のコードが使う種類だけを理由の符号付きで書く。部品の分は部品が持つマニフェストに任せる
- `PrivacyInfo.xcprivacy` が Runner のターゲットのビルドに入っている設定（`project.pbxproj`）
- `scripts/check.sh` の点検: `plistlib` で読み、上の形を確かめる。崩した偽物では失敗する（そのテストも足す）

マスターが確かめるもの（TC-103。手）:

- Xcode のアーカイブで Privacy Report を作り、集めるデータも追跡もないことを見て、結果を `report.md` の「動作確認」の節に書く。
  ジョブはアーカイブを作らず、署名もしない

## 受け入れ確認

- TC-102 が `sh scripts/check.sh` から自動で動いて通る
- TC-103 の手順が `security.md` の「ストアの審査の申告」と `report.md` の「動作確認」の節の書き方にそろっている（実際の確かめはマスター）
- `sh scripts/check.sh` が通る
