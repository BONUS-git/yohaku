# YOH-126 R-067 M2 の FR がなく、範囲・TC・図が空
状態: open
M: M2
種類: 指摘の対応
担当: ジョブ

## 目的

- allocation にある M2 の要件 6 件が、requirements.md に FR として置かれていない（REQ-023・REQ-144・REQ-146・REQ-150・REQ-151・REQ-156）。
- roadmap は `- M2: なし` のままで、M2 の TC・図・仕分けもない。
- G-056 の本文は『（未定）。。』と崩れていて、REQ-151 の写しのままである。
- 出どころは `.ai/reviews/0015-phase-evaluation-2026-12-25.md` の R-067。

## 依存

- 前に要るもの: YOH-125 が done。roadmap の M1 の表のチケットがすべて done（M1 の受け入れ条件を満たしている）

## 範囲

- M2 の要件を、`- 要件: REQ-NNN` の行つきの FR として requirements.md に置く `[assumed]`。
  - REQ-150 は、答えか仕様の見直しを待つ要件。FR の本文は作らず、gaps の行で待つ
- roadmap の「M ごとの FR」に `- M2: FR-…` を書き、M2 の節の目的・依存・受け入れ条件をその FR に合わせる。
- 同じ変更で、次のこともする。
  - M2 の TC をテスト項目書に置く（FR の列に REQ の番号を書く）
  - 受け持つチケットを切り、roadmap §4 の表のそのチケットの行に TC の番号を書く
  - 足したファイルの行を地図に足す
- G-056 の本文を、閉じる条件の形に書き直す。
- 変えないもの: M1 の FR と TC・`.ai/mvp.md`・`.ai/status.md`。

## 受け入れ確認

- requirements.md に、REQ-023・REQ-144・REQ-146・REQ-151・REQ-156 をそれぞれ `- 要件:` の行で受ける FR がある
- roadmap.md の `- M2:` の行が「なし」でなく、FR の番号を持つ
- test-plan.md に M2 の FR の TC があり、各 TC に受け持つチケットの番号が付いていて、そのチケットが tickets/ にある
- gaps.md の G-056 の本文に『。。』がなく、閉じる条件が書いてある
- `sh scripts/check.sh` が通る
