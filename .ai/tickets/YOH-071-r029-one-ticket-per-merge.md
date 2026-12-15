# YOH-071 R-029 YOH-045 が YOH-053 のマージに相乗りした
状態: done
M: M1
種類: 指摘の対応

## 目的

R-029（中・進め方。`.ai/reviews/0008-phase-evaluation-2026-12-16.md`）への対応。YOH-053 を指示されたジョブが、続けて YOH-045 も
実装し、8ca0f54 が YOH-053 のマージ 4d1b78a に入って done になった。YOH-045 の受け入れ確認を見直したかが記録から読めない。
指摘の直し方の案の 2 つを行う: (1) 1 ブランチ・1 マージに 1 チケットにする決まりを `retros.md` に書く。
(2) YOH-045 の受け入れ確認を設計のレビュー（`.ai/reviews/0009-m1-design-docs-review.md`）の対象に入れて、項目ごとに照らす。
YOH-045 は `M: M1` なので M1 にかかわる。直すのは `.ai/` の文書だけで、`gaps.md`・`open-questions.md` に足すものはない。

## 依存

- 前に要るもの: なし

## 範囲

- `.ai/reviews/0009-m1-design-docs-review.md` に、YOH-045 の受け入れ確認の 10 項目を今の文書と git に照らした節を足す
- `.ai/retros.md` に再発防止を足す
- `.ai/INDEX.md` にこのチケットの行を足す
- 変えないもの: `mvp.md`・`design/mock/`・`status.md`・0008（秘書の記録）・ほかのチケットの状態

## 受け入れ確認

- `.ai/reviews/0009-m1-design-docs-review.md` の「## 対象」に、YOH-045 の受け入れ確認の行（出どころ R-029）がある
- `.ai/reviews/0009-m1-design-docs-review.md` に「## YOH-045 の受け入れ確認」の節があり、YOH-045 の受け入れ確認 10 項目それぞれに、
  照らした文書の節と結果の行がある
- `.ai/retros.md` のいちばん上に「指示にないチケットを同じ変更で done にする（R-029）」の節があり、問題・根本原因・
  気づけなかった理由・再発防止があり、再発防止に「1 つの変更（1 ブランチ・1 マージ）で done にするのは、指示されたチケット 1 枚だけ」がある
- `.ai/INDEX.md` の YOH-070 の行の次に YOH-071 の行がある
- `sh scripts/check.sh` が通る
