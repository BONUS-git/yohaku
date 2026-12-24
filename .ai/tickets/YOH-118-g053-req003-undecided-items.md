# YOH-118 G-053 REQ-003 未決定事項を確定仕様にしない（土日祝の調整は作らない）
状態: done
M: M1
種類: 設計の文書
担当: ジョブ
親: YOH-117
依存: なし

## 目的
REQ-003（「未決定事項」の項目は、ユーザーの確認なしに確定仕様として扱わない）を、FR とテスト項目で受ける。
土日祝の調整は M1 では作らず、指定した日（ない日は末日）のまま出す。仕様と受け入れ条件は `.ai/allocation.md` の REQ-003 の行。

## 依存
- 前に要るもの: なし

## 範囲 `[assumed]`
- `.ai/requirements.md` の「定期項目」の表に `要件` の列を足し、FR-011 の行に REQ-003 を書く。FR-011 の要求の文は「土日祝の調整はせず、指定した日（ない日は末日）のまま出す」にする
- `.ai/tests/test-plan.md`: TC-061 の FR の列に REQ-003 を足し、調整の項目と列がないことを確かめる TC-106 を足す。受け持つのは YOH-037
- `.ai/roadmap.md` §4 の表の YOH-037 の行と、YOH-037 の「受け持つ TC」に TC-106 を足し、YOH-037 の前に要るものに YOH-118 を入れる
- R1-F1〜F3（前の変更の見直しの指摘）を繰り返さない。新しい FR の番号は置かない
- 変えない: `.ai/mvp.md`・`scripts/`・`.ai/allocation.md`・`.ai/status.md`

## 受け入れ確認
- `.ai/requirements.md` の FR-011 の行に `[explicit]` と brief.md 4.2 の根拠があり、`要件` の列が REQ-003
- FR-011 は `.ai/roadmap.md` の `- M1:` の行の範囲にある
- `.ai/requirements.md` の「未決定事項」の表の行は、どれも「未決定」か「決定。」か「入れない。」で始まる
- `.ai/tests/test-plan.md` の TC-061 と TC-106 の FR の列に REQ-003 があり、受け持つチケットは YOH-037
- `.ai/roadmap.md` §4 の表の YOH-037 の行と、YOH-037 の「受け持つ TC」に TC-106 がある
- YOH-037 の「前に要るもの」に YOH-118 がある
- `sh scripts/check.sh` が通る
