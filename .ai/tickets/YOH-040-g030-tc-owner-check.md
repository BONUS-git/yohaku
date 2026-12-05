# YOH-040 G-030 段 1〜段 4 の TC と受け持つ実装のチケットのそろいを点検する
状態: done
M: M1
種類: 持ち越しの整理

## 目的

`.ai/triage.md` の仕分け 6 の K-009 と `.ai/gaps.md` の G-030 に対応する。段 1〜段 4 の TC（TC-007〜TC-031）と、
それを受け持つ実装のチケットの番号がそろっていることを点検する。実装はしない。TC も足さない（TC は YOH-027 が書き、
受け持つ番号も YOH-027 が書き入れた）。仕分け 6 の K-008 のとおり、同じ変更で YOH-029 の題を G-029 だけにする。

## 範囲

- 次のそれぞれについて、`.ai/tests/test-plan.md` の TC の行の受け持つチケットの欄と、そのチケットの「受け持つ TC」の
  欄に同じ番号があることを点検する
  - YOH-033（段 1。題に G-025）: TC-007〜TC-014・TC-016〜TC-024・TC-027・TC-030
  - YOH-036（段 3）: TC-025・TC-028
  - YOH-037（段 4）: TC-015・TC-026・TC-029・TC-031
- 点検した結果を `.ai/gaps.md` の G-030 の行に書く（仕分けは「決定」のまま）
- `.ai/tickets/YOH-029-stage2-and-g024-test-cases.md` の題から G-024 を外し、`.ai/INDEX.md` の YOH-029 の行をそろえる
  （YOH-029 の本文・状態・ファイル名は変えない）
- 変えないもの: TC の確かめること・TC-032 以降・`requirements.md`・ADR・`.ai/mvp.md`

## 受け入れ確認

- `.ai/tests/test-plan.md` の TC-007〜TC-014・TC-016〜TC-024・TC-027・TC-030 の受け持つチケットが YOH-033 で、
  YOH-033 の「受け持つ TC」にそのすべてがある
- `.ai/tests/test-plan.md` の TC-025・TC-028 の受け持つチケットが YOH-036 で、YOH-036 の「受け持つ TC」に 2 つともある
- `.ai/tests/test-plan.md` の TC-015・TC-026・TC-029・TC-031 の受け持つチケットが YOH-037 で、YOH-037 の「受け持つ TC」に
  4 つともある
- `.ai/gaps.md` の G-030 の行の仕分けが「決定」で、出どころに YOH-040 がある
- `.ai/tickets/YOH-029-stage2-and-g024-test-cases.md` の 1 行目に入っている G-NNN が G-029 だけである
- `.ai/INDEX.md` のチケットの一覧に YOH-040 の行がある
- `sh scripts/check.sh` が通る
