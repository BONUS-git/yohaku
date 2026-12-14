# YOH-041 R-017 段 3〜段 5 の FR の TC がまだない
状態: open
M: M1
種類: 指摘の対応

## 目的

レビュー 0004 の R-017 に対応する。`.ai/roadmap.md` の段の共通の受け入れ条件（その段の FR の受け入れ確認の行がある）を
段 3〜段 5 について満たすため、TC を書くチケット YOH-030（段 3・段 4）と YOH-038（段 5）を済ませ、実装のチケットの
「受け持つ TC」の欄を具体的な TC の番号にそろえる。

## 順番

1. YOH-030 を済ませて done にする（段 3・段 4 の FR の TC を `.ai/tests/test-plan.md` に書く）
2. 段 5 の FR の TC（TC-080〜TC-085）は、このチケットの変更で書いた（YOH-038 の受け入れ確認の中身を満たす）。
   YOH-038 の残りは状態を done にすることだけで、それを YOH-038 だけの変更で出す
3. チケットの前後は `roadmap.md` の M1 の「着手の前に済ませるチケット」の順に従う。YOH-038 が done になったあとの
   別の変更で、受け入れ確認をすべて満たしたことを確かめ、このチケットを done にする

このチケットは子チケットを切らない。

## 済んだ分

- 段 3（YOH-036 が受け持つ）: TC-046〜TC-055。YOH-036 の「受け持つ TC」は TC-025・TC-028 と TC-046〜TC-055 の各番号
- 段 4（YOH-037 が受け持つ）: TC-056〜TC-079。YOH-037 の「受け持つ TC」は TC-015・TC-026・TC-029・TC-031 と TC-056〜TC-079 の各番号
- 段 5（YOH-039 が受け持つ）: TC-080〜TC-085。YOH-039 の「受け持つ TC」は TC-080・TC-081・TC-082・TC-083・TC-084・TC-085。
  `roadmap.md` の「段の実装のチケットと受け持つ TC」の表にも同じ番号がある
- 残り: YOH-038 の状態を done にすること（受け入れ確認の 1 項目め）。それが済めば、このチケットを done にできる

## 範囲

- YOH-030・YOH-038 の受け入れ確認を満たして done にする
- `.ai/tickets/YOH-036-stage3-implementation.md`・`.ai/tickets/YOH-037-stage4-implementation.md`・
  `.ai/tickets/YOH-038-stage5-fr-test-cases.md`・`.ai/tickets/YOH-039-stage5-implementation.md` にある
  「YOH-030 が足す」「YOH-038 が足す」の書き方を、`.ai/tests/test-plan.md` の具体的な TC の番号に書き換える
- 変えないもの: `brief.md`・`status.md`・`requirements.md`（FR を変えない）・TC-001〜TC-045 の行

## 受け入れ確認

- `.ai/tickets/YOH-030-stage3-4-fr-test-cases.md` と `.ai/tickets/YOH-038-stage5-fr-test-cases.md` の 2 行目が `状態: done` である
- `.ai/tests/test-plan.md` の「FR ごとの受け入れ確認」に、FR-009〜FR-024・FR-035・FR-036 のそれぞれが少なくとも 1 つの
  TC の行に `FR-NNN` の形で書かれている
- 足した TC の番号は TC-046 から続き、どの行にも「自動」か「手」の別と、受け持つ実装のチケットの番号（YOH-NNN）がある
- YOH-036・YOH-037・YOH-038・YOH-039 に「YOH-030 が足す」「YOH-038 が足す」の文が残っていない
- TC-046 以降の各 TC の受け持つチケットと、そのチケットの「受け持つ TC」の欄の TC の番号がそろっている
- TC-001〜TC-045 の行は変わっていない
- `sh scripts/check.sh` が通る
