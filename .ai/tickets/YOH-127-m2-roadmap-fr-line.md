# YOH-127 M2 の FR の一覧を roadmap に固定の書き方で置く
状態: done
M: M2
種類: 設計の文書
担当: ジョブ

## 目的

- 今の M（M2）の FR の一覧が `.ai/roadmap.md` から読めなかった（`- M2: なし`）。allocation で M2 に向かう要件の FR を `requirements.md` に置き、`- M2: FR-NNN〜FR-NNN` の 1 行で読めるようにする。

## 依存

- 前に要るもの: なし

## 範囲

- `.ai/allocation.md` で M2 に向かう要件 6 件（REQ-023・REQ-144・REQ-146・REQ-150・REQ-151・REQ-156）を、`requirements.md` の FR にする `[assumed]`。
  - REQ-150 は OQ-009 の答えを待つので FR を作らない（`gaps.md` で待つ）
  - 残り 5 件に FR-039〜FR-043 を置く（`- 要件: REQ-NNN`）
- `roadmap.md` に `- M2: FR-039〜FR-043` を書く。範囲を広げない・新しい機能を足さない。
- 同じ変更で、同じ論点の行をそろえる: `allocation.md` は変えず、`gaps.md`（G-003・G-004・G-016・G-056）・`features.md`・`brief-map.md`・`diagrams/roadmap.md`・`INDEX.md`
- 足した FR の TC を `tests/test-plan.md` に足す（TC-109〜TC-115。FR の列に REQ の番号）。受け持つチケットは YOH-128
- 変えないもの: `scripts/`・`app/`・`.ai/mvp.md`・モック・`.ai/status.md`・`.ai/reviews/`・`.ai/allocation.md`・`.ai/open-questions.md`

## 受け入れ確認

- `.ai/roadmap.md` に `- M2:` で始まる行が 1 行ある
- その行の FR がすべて `.ai/requirements.md` にある
- その行の FR がそれぞれ、`.ai/tests/test-plan.md` の TC の行の 2 列目に 1 回以上出る
- 地図に `.ai/tickets/YOH-127-m2-roadmap-fr-line.md` の行がある
- `sh scripts/check.sh` が通る
