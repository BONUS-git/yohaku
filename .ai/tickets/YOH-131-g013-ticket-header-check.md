# YOH-131 G-013 チケットの 3・4 行目（M・種類）を点検する
状態: open
M: M2
種類: 実装
担当: ジョブ

## 目的

- チケットの 3 行目（`M:`）・4 行目（`種類:`）を `check.sh` から確かめる。今は `M:`・`種類:` の行がないチケットがある（YOH-007・PRO-003・YOH-001・YOH-002・YOH-004）。

## 依存

- 前に要るもの: `roadmap.md` の M1 の表のチケットがすべて done（M1 の受け入れ条件を満たしている）

## 範囲

- `scripts/checks/ticket_header.sh` を足す。点検は、`.ai/tickets/` の各チケットの 3 行目が `M:`、4 行目が `種類:` で始まることを確かめる。自分のテスト（良い例・悪い例）を同じファイルに入れる。
- `scripts/check.sh` には `scripts/checks/*.sh` をすべて動かす行がまだないので、最初の 1 回としてその行だけを足す（`CLAUDE.md` の決まりで、承認を待たない）。ほかの命令は変えない。
- `M:`・`種類:` の行がないチケット（YOH-007・PRO-003・YOH-001・YOH-002・YOH-004）に、その行を足す `[assumed]`。
- 変えないもの: `.ai/mvp.md`・`.ai/status.md`・`standards/`・`.github/`

## 受け入れ確認

- `scripts/checks/ticket_header.sh` があり、`sh scripts/check.sh` から動く
- 3・4 行目が決まった形でないチケットを足すと、点検が落ちる（ファイルの中のテストで確かめる）
- すべてのチケットの 3 行目が `M:`、4 行目が `種類:` で始まる
- `gaps.md` の G-013 の行が「決定」で、理由に `残りはない` がある
- `sh scripts/check.sh` が通る
