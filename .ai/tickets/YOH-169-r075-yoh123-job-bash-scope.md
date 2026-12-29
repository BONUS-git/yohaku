# YOH-169 R-075 ジョブの Bash の絞りで YOH-123 を満たせない
状態: open
M: M2
種類: 指摘の対応
担当: ジョブ

## 目的

- 2026-12-27 の YOH-123 のジョブでは、Bash が `sh scripts/check.sh` だけに絞られていた。prepare.sh・`command -v flutter`・PATH の表示は断られた。
- `check.sh` は flutter の道を出さない。そのため、YOH-123 の受け入れ確認（prepare.sh の前の PATH・`.flutter-sdk/`・使われた flutter の道）は、ジョブの道具の範囲では満たせない。
- retros と G-044 にある「秘書が prepare.sh を動かして確かめる」の結果は、どの文書にもない。
- 出どころは `.ai/reviews/0017-phase-evaluation-2026-12-29.md` の R-075。この変更では直さない（直すのはあとの変更）。

## 依存

- 前に要るもの: なし
- 設計の文書: `.ai/retros.md` の Flutter の用意の確かめの 1 回目の節、`.ai/gaps.md` の Flutter の用意の行、`.ai/environment.md`、ADR 0010

## 範囲

どちらの案にするかは、直す変更が決めて理由を書く（`[assumed]`）。

- (a) `scripts/checks/` に確かめを 1 ファイル足す。prepare.sh の出力・使われた flutter の道・`flutter --version` をそこで出させ、YOH-123 を `check.sh` だけで確かめられる形に書き直す。
- (b) 秘書がワークツリーで prepare.sh を動かした結果（日・PATH・道・版）を YOH-123 に書き、その記録で閉じる形に書き直す。
- どちらでも、retros と G-044 の理由を、選んだ形の今の状態に書き直す。
- 変えないもの: `check.sh` の命令の行・`scripts/prepare.sh`・ADR 0010・OQ-008 の決定・`.ai/status.md`・`.ai/mvp.md`・`.github/`。

## 受け入れ確認

- YOH-123 の範囲と受け入れ確認の各項目が、`check.sh` の出力か、YOH-123 に書かれた秘書の記録のどちらかで確かめられる
- (a) の形なら、`scripts/checks/` に足したファイルがあり、`check.sh` の命令の行は変わっていない
- retros と G-044 が、選んだ形と食い違わない
- `sh scripts/check.sh` が通る
