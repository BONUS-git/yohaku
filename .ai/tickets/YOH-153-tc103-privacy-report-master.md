# YOH-153 TC-103 Xcode の Privacy Report を見て記録する
状態: open
M: M1
種類: 実装
担当: マスター

## 目的

`security.md` の「ストアの審査の申告」の確かめのうち、マスターの作業。Mac の Xcode でアーカイブを作り、Privacy Report で集めるデータも追跡も
ないことを見て、`report.md` の「動作確認」の節に書く（NFR-001・NFR-004）。YOH-104 の子。TC-103 を受け持つ。

## 依存

- 前に要るもの: `roadmap.md` の「準備書の審査の行を作るチケット」の表の、YOH-153 の行の「前に要るもの」が done
- `environment.md` の「マスターが用意するもの」（Mac の Xcode と Apple ID）

## 範囲

- マスターがするもの `[assumed]`: Xcode でアーカイブを作り、Privacy Report を出して、集めるデータも追跡もないことを見る。
  日・Xcode の版・見た結果を `report.md` の「動作確認」の節に書く（`tests/test-plan.md` の TC-103）
- ジョブが作るもの: なし（`PrivacyInfo.xcprivacy` とその点検は YOH-104、Runner の資源への組み込みは YOH-165 が入れる。ジョブはアーカイブを作らず、署名もしない）

## 受け入れ確認

- TC-103 の結果（日・Xcode の版・見た結果）が `report.md` の「動作確認」の節にある
