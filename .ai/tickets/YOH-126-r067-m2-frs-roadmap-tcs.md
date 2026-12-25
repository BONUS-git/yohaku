# YOH-126 R-067 M2 の FR がなく、範囲・TC・図が空
状態: open
M: M2
種類: 指摘の対応
担当: ジョブ

## 目的

- M2 の FR（FR-039〜FR-043）と TC（TC-109〜TC-115）は YOH-127 で置き、受け持つチケットは YOH-128 を切った。
- 出どころは `.ai/reviews/0015-phase-evaluation-2026-12-25.md` の R-067。

## 依存

- 前に要るもの: `roadmap.md` の M1 の表のチケットがすべて done（M1 の受け入れ条件を満たしている）。YOH-127 が done。YOH-125 が done

## 範囲

- TC-109〜TC-115 を受け持つチケット（YOH-128）を切り、`roadmap.md` の受け持つ TC の表にその行を書き、`tests/test-plan.md` の受け持つチケットの欄にその番号を書いた。残りは YOH-128 の実装。
- 受け持つチケットは、REQ-150（FR-044。TC-117〜TC-122 は YOH-157・YOH-158・YOH-159 が受け持つ。G-054・YOH-142）を含めない。
- 足したファイルの行を地図に足す。
- 変えないもの: M1 の FR と TC・`.ai/mvp.md`・`.ai/status.md`。

## 受け入れ確認

- test-plan.md の TC-109〜TC-115 のそれぞれに、受け持つチケットの番号が付き、そのチケットが tickets/ にある
- `roadmap.md` の M2 の節の表に、そのチケットの行と TC の番号がある
- gaps.md の G-056 の閉じる条件を満たしている
- `sh scripts/check.sh` が通る
