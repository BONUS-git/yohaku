# YOH-089 G-041 段 1 の子への分けと TC の付け直しの帳簿をそろえる
状態: done
M: M1
種類: 持ち越しの整理

## 目的

`.ai/triage.md` の仕分け 20 の K-012 と、`.ai/gaps.md` の G-041 に対応する。G-041 は K-011 の案で決まり、残りはない。
中身は `roadmap.md` と YOH-033・YOH-080〜YOH-086 に入っている。それを受け持つチケットが帳簿にないので、
題に G-041 だけを持つチケットとして置く。実装はしない。TC も足さない。

## 範囲

- このチケットを置き、`.ai/INDEX.md` のチケットの一覧に行を足す
- `.ai/gaps.md` の G-041 の行の出どころに K-012 と YOH-089 を足す（仕分け・向かう M・理由は変えない）
- 変えないもの: `.ai/gaps.md` の G-041 の出どころのほか・`.ai/roadmap.md`・`.ai/tests/test-plan.md`・ほかのチケット・ADR・`.ai/mvp.md`

## 受け入れ確認

- このチケットの 1 行目にある G-NNN は G-041 だけである。2〜4 行目は `状態: done`・`M: M1`・`種類: 持ち越しの整理`
- `.ai/gaps.md` の G-041 の行の出どころに YOH-089 がある
- `.ai/INDEX.md` のチケットの一覧に `.ai/tickets/YOH-089-g041-stage1-split-bookkeeping.md` の行がある
- `sh scripts/check.sh` が通る
