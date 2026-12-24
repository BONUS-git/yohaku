# YOH-088 G-039 OCR の読み取りの層 A の flutter test を作る
状態: open
M: M1
種類: 実装
担当: ジョブ

## 目的

`.ai/gaps.md` の G-039 の (a) の後半。YOH-077 が作った入力（`app/test_resources/ocr_layer_a/cases.json`）を読み、
レシートの読み取り（FR-026）が、完全に読めたときの文字の行から合計金額・日付・店名を正解どおりに取ることを確かめる（TC-001）。
YOH-073 の子。TC-001 を受け持つ。

## 依存

- 前に要るもの: `roadmap.md` の「段の受け入れ条件の計測を作るチケット」の表の、YOH-088 の行の「前に要るもの」が done・OQ-008 の答えが出ている（`open-questions.md`。ジョブの環境で Flutter SDK が動く）
- `roadmap.md` の M1 の「着手の前に済ませるチケット」の表の下の (e)（着手の前に範囲の画面と機能を数え、2 つ以上なら先に子に分ける）
- `app/`（Flutter のプロジェクト）とレシートの読み取り（FR-026。`architecture.md`）
- `environment.md`（`scripts/check.sh` から `flutter test` を動かす準備）

## 範囲

- `app/test/ocr/` に、`cases.json` の行を読み取りに渡し、合計金額・日付・店名が正解どおりかを確かめる `flutter test`（TC-001）を置き、
  `scripts/check.sh` から動かす。テストの名前に `TC_001` を入れる。Python は呼ばず、JSON を読むだけにする
- 変えない: YOH-018・YOH-077 の道具・一覧・集計の仕様（変えるなら TC-002・TC-003・TC-090・TC-092 も同じ変更で直す）

## 受け入れ確認

- TC-001 が `sh scripts/check.sh` から動き、通る（skip にしない）
- `sh scripts/check.sh` が通る
