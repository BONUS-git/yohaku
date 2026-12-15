# YOH-054 R-025 M1 の範囲の図が構成図の流用だけ
状態: open
M: M1
種類: 指摘の対応

## 目的

地図は、保存の形とライフサイクル（`db.md`）・冪等性と取り込みの順（`async.md`）・層と操作（`api.md`）の図を、
どれも `diagrams/architecture.md` に向けている。その図は部品の flowchart で、表も状態も処理の順も描いていない
（レビュー 0007 の R-025・E-029）。M1 の中心の流れのシーケンス図・表の ER 図・回の状態遷移図を足し、地図をそれらに向ける。

## 依存

- 前に要るもの: なし。`roadmap.md` の M1 の表には入れない、表の外のチケット

## 範囲

- 次の 3 つの図を作り、どれにも `- FR:`・`- ADR:`・`- 確かめた M: M1` の行と ```mermaid のブロックを置く
  - `.ai/diagrams/capture-sequence.md`: 撮る → 確認カード → 保存 → 月表示の `sequenceDiagram`（FR-025〜FR-030・FR-005）。
    `async.md` の ③ と `api.md` の操作の名前にそろえる
  - `.ai/diagrams/er.md`: `db.md` の 4 つの表（`entries`・`recurring_items`・`event_links`・`settings`）の `erDiagram`（ADR 0006）
  - `.ai/diagrams/occurrence-states.md`: 回（予定・実績・スキップ・修正した回）の `stateDiagram-v2`（ADR 0003）
- `.ai/INDEX.md` の「知りたいこと」の表の db・async・api の 3 行の図の列を、`diagrams/architecture.md` から次に向け直す
  - db の行 → `er.md`・`occurrence-states.md`
  - async の行 → `capture-sequence.md`・`occurrence-states.md`
  - api の行 → `capture-sequence.md`
- `.ai/INDEX.md` の「文書と図の一覧」に 3 つの図を載せる
- 図と `db.md`・`async.md`・`api.md` が食い違えば、同じ変更で文書を直す
- 変えない文書: `mvp.md`・`roadmap.md`・`design/`・`brief.md`・`status.md`・`scripts/`

## 受け入れ確認

- `capture-sequence.md` に ```mermaid の `sequenceDiagram`、`er.md` に `erDiagram`、`occurrence-states.md` に
  `stateDiagram-v2` があり、3 つのどれにも `- FR:`・`- ADR:`・`- 確かめた M: M1` の行がある
- `er.md` に `entries`・`recurring_items`・`event_links`・`settings` の 4 つの表の名前がある
- `.ai/INDEX.md` の db・async・api の 3 行の図の列が `diagrams/architecture.md` を指さず、範囲に書いた図を指す
- `.ai/INDEX.md` の「文書と図の一覧」に 3 つの図がある
- `sh scripts/check.sh` が通る
