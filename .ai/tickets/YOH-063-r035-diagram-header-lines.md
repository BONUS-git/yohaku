# YOH-063 R-035 図の冒頭の FR・ADR の行に過不足がある
状態: open
M: M1
種類: 指摘の対応

## 目的

`.ai/reviews/0009-m1-design-docs-review.md` の R-035・R-043・R-044 を直す。図の `- FR:`・`- ADR:` の行が、図の中身と指す FR・ADR の
本文に合っていない。ユースケース図の線と名前、ER 図の NOT NULL・CHECK・既定の書き方もそろえる。

## 依存

- 前に要るもの: なし

## 範囲

- `.ai/diagrams/er.md`・`occurrence-states.md`・`capture-sequence.md`・`usecase.md` の `- FR:`・`- ADR:` を、図が実際に描くものだけにする
  （金額の上限の出どころは FR-038）
- `usecase.md` の線と名前を `features.md` に合わせる（R-043）。`er.md` の列の注記の書き方をそろえる（R-044）
- 変えない: `.ai/mvp.md`・`.ai/roadmap.md`・`.ai/design/`・`.ai/status.md`・ADR

## 受け入れ確認

- 4 つの図の `- FR:`・`- ADR:` の各項目を、指す FR・ADR の本文と図の中身に照らして確かめた
- `er.md` の金額の上限の出どころが FR-038 になっている
- `usecase.md` の線と名前が `features.md` と合う
- `er.md` の NOT NULL・CHECK・既定の書き方が列ごとにそろっている
- `sh scripts/check.sh` が通る
