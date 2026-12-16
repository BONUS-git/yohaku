# YOH-092 R-049 secure_delete と wal_checkpoint の TC を足す
状態: open
M: M1
種類: 指摘の対応

## 目的

R-049（中。`.ai/reviews/0010-m1-security-review.md`）への対応。`security.md` の「端末内の保存」と `db.md` にある
`PRAGMA secure_delete = ON` と、削除の確定のあとの `PRAGMA wal_checkpoint(TRUNCATE)` に、TC も受け持つチケットもない。

## 依存

- 前に要るもの: なし

## 範囲

- `.ai/tests/test-plan.md` に、`secure_delete` を確かめる TC（受け持ち YOH-081）と、`wal_checkpoint` を確かめる TC
  （受け持ち YOH-084）を足す
- `.ai/roadmap.md` §4 の表の YOH-081・YOH-084 の行の TC の番号と、各チケットの「受け持つ TC」の欄に足した番号を書く
- 変えないもの: コード・`security.md`・`db.md`・`mvp.md`・`status.md`・ほかのチケットの状態

## 受け入れ確認

- `.ai/tests/test-plan.md` に `secure_delete` を含む TC の行があり、受け持つチケットが YOH-081 である
- `.ai/tests/test-plan.md` に `wal_checkpoint` を含む TC の行があり、受け持つチケットが YOH-084 である
- `.ai/roadmap.md` の「段の実装のチケットと受け持つ TC」の表の YOH-081・YOH-084 の行に、それぞれの TC の番号がある
- YOH-081・YOH-084 のチケットの「受け持つ TC」の欄に、同じ番号がある
- `sh scripts/check.sh` が通る
