# YOH-095 R-052 バックアップから外す守りの手の TC を足す
状態: done
M: M1
種類: 指摘の対応

## 目的

R-052（中。`.ai/reviews/0010-m1-security-review.md`）への対応。`security.md` の脅威の表は、OS のバックアップから外す守り
（NFR-008・ADR 0008）の確かめ方を「自動と手」とするが、test-plan の TC は自動（TC-042・TC-043）だけで、手の TC がない。

## 依存

- 前に要るもの: なし

## 範囲

- `.ai/tests/test-plan.md` に、実機でバックアップから外れていることを確かめる手の TC を足す（iOS は iCloud
  バックアップに含まれるデータの一覧にアプリのデータがないこと、Android は `adb backup` などでアプリのデータが出ないこと）。
  受け持ちは YOH-086（段 1 の実機の確かめ）
- `.ai/roadmap.md` §4 の表の YOH-086 の行の TC の番号と、YOH-086 の「受け持つ TC」の欄に足した番号を書く
- 変えないもの: コード・`security.md`・`mvp.md`・`status.md`・ほかのチケットの状態

## 受け入れ確認

- `.ai/tests/test-plan.md` に、バックアップを含む手の TC の行があり、受け持つチケットが YOH-086 である
- `.ai/roadmap.md` の「段の実装のチケットと受け持つ TC」の表の YOH-086 の行に、その TC の番号がある
- YOH-086 のチケットの「受け持つ TC」の欄に、同じ番号がある
- `sh scripts/check.sh` が通る
