# YOH-150 G-058 retros に YOH-078 の 2 回目を足す
状態: open
M: M2
種類: 指摘の対応
担当: ジョブ

## 目的

- R-065: `.ai/retros.md` に、YOH-078 の 2 回目（前に要る YOH-114 が open のまま出た）の事実・原因・再発防止がない。足して、ジョブを出す前に前に要るものを照らす決まりを残す。

## 依存

- 前に要るもの: なし

## 範囲

- `.ai/retros.md` に YOH-078 の 2 回目の事実・原因・再発防止を足す。
- 結果を `gaps.md` の G-058 の理由に書く。
- 変えないもの: `.ai/mvp.md`・`.ai/status.md`・`standards/`・`.github/`

## 受け入れ確認

- `retros.md` に YOH-078 の 2 回目の事実・原因・再発防止がある
- `gaps.md` の G-058 の理由に足した結果がある
- `sh scripts/check.sh` が通る
