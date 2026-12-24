# YOH-117 G-053 M1 の要件 4 件を受ける FR とテスト項目を起こす
状態: open
M: M1
種類: 設計の文書
担当: ジョブ

## 目的
REQ-003・REQ-020・REQ-022・REQ-091 は、`requirements.md` にも `test-plan.md` にも REQ の番号がなく、どの FR・TC にも受けられていない。
仕様と受け入れ条件（`.ai/allocation.md` のその行）に合わせて、受ける FR・NFR とテスト項目を REQ の番号つきで起こし、受け持つチケットを切る。

## 依存
- 前に要るもの: なし

## 範囲 `[assumed]`
子の YOH-118〜YOH-121 で起こす（1 件に 1 枚）。

| 要件 | 子のチケット | 受ける FR |
|---|---|---|
| REQ-003 | YOH-118 | FR-011 |
| REQ-020 | YOH-119 | FR-017・FR-021 |
| REQ-022 | YOH-120 | FR-008 |
| REQ-091 | YOH-121 | FR-002・FR-028・FR-038 |

- 新しい FR の番号は置かない。M1 は FR-001〜FR-038 だけを作る（`.ai/allocation.md` の REQ-022 の仕様）ので、既にある FR の `要件` の列で受ける
- 変えない: `.ai/mvp.md`・`.ai/allocation.md` の中身

## 受け入れ確認
- 範囲の表の子のチケットが、すべて done
- `.ai/gaps.md` の G-053 の理由に、4 件それぞれの受け先がある
- `sh scripts/check.sh` が通る
