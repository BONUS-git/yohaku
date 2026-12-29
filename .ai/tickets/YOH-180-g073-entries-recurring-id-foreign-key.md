# YOH-180 G-073 entries.recurring_id に外部キーを付ける
状態: open
M: M1
種類: 実装
担当: ジョブ

## 目的

YOH-081 が作った版 1 の `entries` には `recurring_id` の外部キーがない（`db.md`・ADR 0006・ADR 0017）。
`recurring_items` ができたところで付け、定期項目を消しても残る回が壊れないようにする。

YOH-037 の受け入れ確認にある G-073 の項目（`entries.recurring_id` の外部キーとそのテスト）と同じものを、このチケットも受け持つ。
どちらの変更で済ませても、両方の受け入れ確認を同じ変更で満たす（片方だけ done にしない）。

## 依存

- 前に要るもの: YOH-037 が done（`recurring_items` を足していること）。YOH-037 と同じ変更で済ませてもよい

## 範囲

- `app/lib/data/schema.dart` の版 1 の `onCreate` の DDL に `REFERENCES recurring_items(id) ON DELETE SET NULL` を付ける。ALTER は使わず DDL を直すだけにする `[assumed]`
- DB を開く処理で `PRAGMA foreign_keys = ON` が効いていることを確かめる
- `db.md` の `recurring_id` の行、`diagrams/er.md` の注記、`.ai/gaps.md` の G-073 の理由（「TC-015 の流れ」を TC-067 に直す）を今の状態に書き直す
- 変えないもの: `.ai/mvp.md`・`.ai/roadmap.md`・`.ai/status.md`・`standards/`・`.github/`

## 受け入れ確認

- `schema.dart` にこの外部キーがある
- TC-067（FR-015・YOH-037）の流れのテストで、定期項目を消すと残る回の `recurring_id` が NULL になる
- YOH-037 の受け入れ確認の G-073 の項目も、同じ変更で満たされている
- `sh scripts/check.sh` がネットワークなしで通る
