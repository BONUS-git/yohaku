# YOH-066 R-038 NFR-010（月表示 1 秒以内）を測る TC がない
状態: open
M: M1
種類: 指摘の対応

## 目的

`.ai/reviews/0009-m1-design-docs-review.md` の R-038 を直す。`roadmap.md` が NFR-010 の計測の結果を求めるのに、
`.ai/tests/test-plan.md` に測る TC がない。

## 依存

- 前に要るもの: なし

## 範囲

- `.ai/tests/test-plan.md` に NFR-010 の TC（件数・端末・測り方・自動か手か）を足す
- TC の行を足す同じ変更で、受け持つチケット（段 1 の実装のチケットなど）を決め、`.ai/roadmap.md` §4 の表のそのチケットの行に TC の番号を書く
- 変えない: `.ai/mvp.md`・`.ai/status.md`

## 受け入れ確認

- test-plan.md に NFR-010 の TC がある
- TC の受け持つチケットが書いてあり、`roadmap.md` §4 の表の行にその番号がある
- `sh scripts/check.sh` が通る
