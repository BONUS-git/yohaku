# YOH-172 段 3 カレンダーを実機と仮想端末で確かめて記録する
状態: open
M: M1
種類: 実機の確認
担当: マスター

## 目的

TC-052〜TC-055・TC-127 の確かめを動かし、`report.md` の「動作確認」に記録する（ADR 0015）。

## 依存

- 前に要るもの: `roadmap.md` §4 の表の YOH-172 の行の段 3 の実装のチケット（YOH-036）が done（このチケットは、ほかのチケットの「依存」に書かない）
- `tests/test-plan.md` の TC-052〜TC-055・TC-127 の行

## 範囲

- マスターがするもの `[assumed]`:
  - 仮想端末（Android）: `sh scripts/e2e-build.sh android e2e/TC-053-calendar-read-and-create.yaml e2e/TC-055-calendar-permission-denied.yaml` を動かす（台本が APK を作り、流れごとに入れ直して流れを動かす）。流れの文言・目印が合わなければ、直す点を秘書に頼んでチケットにする
  - iOS の実機（TC-052・TC-054）: 機内モードで TC の手順を通す（iOS は仮想端末にしない。理由は test-plan の行）
  - Android の実機（TC-127）: 撮影と写真の選択からの取り込みを通す
  - 確かめた日・OS の版・結果を `report.md` の「動作確認」に書く
- ジョブが作るもの: なし（流れは YOH-170、準備の台本は YOH-175、画面の目印は YOH-036）

## 受け入れ確認

- TC-052・TC-053・TC-054・TC-055・TC-127 の結果が `report.md` の「動作確認」にある
