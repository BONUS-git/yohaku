# YOH-049 requirements.md の各要求に出どころの区別をそろえる
状態: done
M: M1
種類: 指摘の対応

## 目的

目標の受け入れ条件 1（各要求に [explicit]・[inferred]・[assumed] の区別）を満たしたと示す。
`.ai/requirements.md` の機能要件と非機能要件を 1 件ずつ `brief.md`・`brief-map.md` に照らし、
どの要求にも区別が 1 つだけ付き、[assumed] には理由があることを確かめる。

## 依存

- 前に要るもの: なし

## 範囲

- `.ai/requirements.md` の機能要件（FR-001〜FR-038）と非機能要件（NFR-001〜NFR-018）の各行の「区分」の列を読み、
  区別が 1 つだけ付いているかを確かめる。付いていない・2 つ以上付いている行には、`brief.md` と `brief-map.md` に照らして 1 つだけを付ける
- 確かめた結果: 56 件のすべてに区別が 1 つだけ付いており、`brief.md` と照らして付け直す要求はない（付け足し・付け直しは 0 件）
  - `[explicit]`: 44 件（FR 36 件・NFR 8 件）
  - `[inferred]`: 7 件（FR-016・NFR-006・NFR-007・NFR-011・NFR-016・NFR-017・NFR-018）
  - `[assumed]`: 5 件（FR-038・NFR-008・NFR-009・NFR-010・NFR-015）。どれも「根拠」の列に理由が 1 文ある
- 凡例: `requirements.md` の冒頭の「区分」の行に 3 つの区別の意味がすでにあるので、直さない
- 要求の行でない `[assumed]`（お金の記録の表の下の注記にある「今日」の扱い）は、要求の行として数えない
- `brief-map.md`・`features.md`・`open-questions.md` と照らし、区別の食い違いはない（直すものはない）
- `.ai/INDEX.md` にこのチケットを載せる
- 変えないもの: `brief.md`・`mvp.md`・`design/mock/`・`status.md`・`scripts/`・ADR・要求の中身（範囲）

## 受け入れ確認

- `.ai/requirements.md` の FR-001〜FR-038 の各行（各節）に [explicit]・[inferred]・[assumed] のどれか 1 つだけがある
- `.ai/requirements.md` の NFR の各行（各節）に同じく 1 つだけがある
- [assumed] の要求には理由が 1 文ある
- `.ai/requirements.md` に 3 つの区別の意味を書いた凡例がある
- `sh scripts/check.sh` が通る
