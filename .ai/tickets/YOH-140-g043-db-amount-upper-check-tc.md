# YOH-140 G-043 DB の金額の上限の CHECK を確かめる TC を足す
状態: open
M: M2
種類: 指摘の対応
担当: ジョブ

## 目的

- DB の CHECK の上限（`amount_yen <= 9999999999`）を直に入れて断られることを確かめる TC がない（0 は TC-009・TC-058）。入力の確かめ（TC-021・TC-022）が先に守るので M1 は止まらないが、M2 で足す `[assumed]`。

## 依存

- 前に要るもの: `roadmap.md` の M1 の表のチケットがすべて done（M1 の受け入れ条件を満たしている）。YOH-081 が done

## 範囲

- `tests/test-plan.md` に自動の TC を足す: `amount_yen = 10000000000` は断られ、`9999999999` は入る。
- テストを `app/test/` に書き、`check.sh` の `flutter test` から動かす。
- 変えないもの: `.ai/mvp.md`・`.ai/status.md`・`standards/`・`.github/`

## 受け入れ確認

- `tests/test-plan.md` に上の TC があり、受け持つチケットがこのチケット
- `app/test/` のテストが、10000000000 を断り、9999999999 を入れることを確かめ、`sh scripts/check.sh` から動く
- `gaps.md` の G-043 の行が「決定」で、理由に `残りはない` がある
- `sh scripts/check.sh` が通る
