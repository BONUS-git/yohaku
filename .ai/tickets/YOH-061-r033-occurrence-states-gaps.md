# YOH-061 R-033 状態遷移図に日付の編集と求める回が実績になる遷移と枠の条件がない
状態: open
M: M1
種類: 指摘の対応

## 目的

`.ai/reviews/0009-m1-design-docs-review.md` の R-033 を直す。`.ai/diagrams/occurrence-states.md` が、日付の編集（⑥ を含む）・
求める回が実績になる遷移・保存した回がある枠で求める回を出さない条件を描いていない。

## 依存

- 前に要るもの: なし

## 範囲

- `.ai/diagrams/occurrence-states.md`: エントリに日付の編集の遷移（⑥ を含む）、求める回に実績になる遷移と枠の条件を足す
- `.ai/api.md`・`.ai/async.md`・`.ai/db.md` と食い違うところは同じ変更で直す
- 変えない: `.ai/mvp.md`・`.ai/roadmap.md`・`.ai/design/`・`.ai/status.md`

## 受け入れ確認

- 図に日付の編集の遷移（⑥ を含む）がある
- 図の求める回に実績になる遷移と枠の条件がある
- 図が `db.md`・`async.md`・ADR 0003・ADR 0006 と合う
- `sh scripts/check.sh` が通る
