# YOH-077 G-039 OCR の読み取りの層 A のテストを作る
状態: open
M: M1
種類: 実装

## 目的

`.ai/gaps.md` の G-039 の (a)。YOH-018 が作った文字の行（`app/tool/ocr_samples/lines.py` の `build_lines`）の上に、
レシートの読み取りの確かめ（TC-001）を足す。YOH-073 の子。TC-001 を受け持つ。

## 依存

- 前に要るもの: `roadmap.md` の「段の受け入れ条件の計測を作るチケット」の表の、YOH-077 の行の「前に要るもの」が done
- `roadmap.md` の M1 の「着手の前に済ませるチケット」の表の下の (e)（着手の前に範囲の画面と機能を数え、2 つ以上なら先に子に分ける）
- `app/`（Flutter のプロジェクト）とレシートの読み取り（FR-026。`architecture.md`）
- `environment.md`（`scripts/check.sh` から `flutter test` を動かす準備）

## 範囲

- `app/test/ocr/` に、完全に読めたときの文字の行（`build_lines` が作る行）から、レシートの読み取りが合計金額・日付・店名を
  正解どおりに取ることを確かめる `flutter test`（TC-001）を置き、`scripts/check.sh` から動かす。テストの名前に `TC_001` を入れる
- 変えない: YOH-018 の道具・一覧・集計の仕様（変えるなら TC-002・TC-003・TC-090 も同じ変更で直す）

## 受け入れ確認

- TC-001 が `sh scripts/check.sh` から動き、通る（skip にしない）
- `sh scripts/check.sh` が通る
