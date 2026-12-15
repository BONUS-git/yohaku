# YOH-064 R-036 「画面との対応」が画面に出ている FR を落としている
状態: done
M: M1
種類: 指摘の対応

## 目的

`.ai/reviews/0009-m1-design-docs-review.md` の R-036 を直す。`.ai/features.md` の「画面との対応」が、モックの画面に出ている
FR-003・FR-007 を落とし、48 行の「画面を持たない FR」の列挙と食い違う。

## 依存

- 前に要るもの: なし

## 範囲

- `.ai/features.md` の「画面との対応」の表と 48 行の列挙を、モックの画面（`.ai/design/mock/a-paper-gray/`）に照らして直す
- 変えない: `.ai/mvp.md`・`.ai/design/`・`.ai/status.md`

## 受け入れ確認

- モックの 7 画面に出る FR が、表の FR の列にすべてある
- 「画面を持たない FR」の列挙が、どの画面にも出ない FR だけになっている
- `sh scripts/check.sh` が通る
