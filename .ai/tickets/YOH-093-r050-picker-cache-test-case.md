# YOH-093 R-050 選ぶ部品のキャッシュの写しを消す TC を足す
状態: done
M: M1
種類: 指摘の対応

## 目的

R-050（中。`.ai/reviews/0010-m1-security-review.md`）への対応。`db.md` の「画像」と `api.md` の `ImageStore.sweep` にある、
選ぶ部品が作るキャッシュの写しを消す守りに、TC がない。

## 依存

- 前に要るもの: なし

## 範囲

- `.ai/tests/test-plan.md` に、キャッシュの写しが取り込みのあとに残らないことを確かめる TC（受け持ち YOH-034）を足す
- `.ai/roadmap.md` §4 の表の YOH-034 の行と、YOH-034 の「受け持つ TC」の欄に、足した番号を書く
- 変えないもの: コード・`security.md`・`db.md`・`api.md`・`mvp.md`・`status.md`・ほかのチケットの状態

## 受け入れ確認

- `.ai/tests/test-plan.md` に、選ぶ部品のキャッシュの写しを消すことを確かめる TC の行があり、受け持つチケットが YOH-034 である
- `.ai/roadmap.md` の「段の実装のチケットと受け持つ TC」の表の YOH-034 の行に、その TC の番号がある
- YOH-034 のチケットの「受け持つ TC」の欄に、同じ番号がある
- `sh scripts/check.sh` が通る
