# YOH-178 G-071 保存の形式を移すテストの土台を作る
状態: open
M: M1
種類: 実装
担当: ジョブ

## 目的

YOH-081 は版 1 の `entries` を作ったが、保存の形式を移す処理を確かめるテストの土台がない
（`db.md` の「保存の形式の版と移す処理」・ADR 0017・NFR-017・RK-006）。M1 の表がそろったところで、土台を作る。

## 依存

- 前に要るもの: YOH-037（`recurring_items`・`event_links`）と YOH-085（`settings`）が done

## 範囲

- 版 1 の DDL（M1 の 4 表）の写しを `app/drift_schemas/` に置く
- その写しの DDL で作った DB を最新へ移すテストを `app/test/` に置く。`sqlite_master` の形とデータが残ることを確かめる。drift の `SchemaVerifier` は使わない
- `tests/test-plan.md` に部品の TC を足し、YOH-178 を受け持ちに付ける。`.ai/roadmap.md` §4 の表の YOH-178 の行に、足した TC の番号を書く
- `.ai/gaps.md` の G-071 の理由を今の状態に書き直す
- 変えないもの: `.ai/mvp.md`・`.ai/status.md`・`standards/`・`.github/`（`.ai/roadmap.md` は §4 の表の YOH-178 の行だけ直す）

## 受け入れ確認

- `app/drift_schemas/` に、M1 の 4 表を含む版 1 の DDL の写しがある
- 移すテストが、形とデータの残りを確かめて通る。その TC に YOH-178 が付いている
- `.ai/roadmap.md` §4 の表に YOH-178 の行と、足した TC の番号がある
- `sh scripts/check.sh` がネットワークなしで通る
