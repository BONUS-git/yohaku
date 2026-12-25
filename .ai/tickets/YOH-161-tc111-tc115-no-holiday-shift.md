# YOH-161 TC-111・TC-115 土日祝で支払い日をずらさないテストを作る
状態: open
M: M2
種類: 実装
担当: ジョブ
親: YOH-155

## 目的

- FR-040・REQ-144 の確かめ（TC-111・TC-115）を作る。YOH-155 の子。

## 依存

- 前に要るもの: `roadmap.md` の M1 の表のチケットがすべて done（M1 の受け入れ条件を満たしている）

## 範囲

- TC-115: `app/test/domain/recurrence_no_holiday_shift_test.dart` `[assumed]`
- TC-111: `app/test/ui/recurring_no_holiday_adjustment_test.dart` `[assumed]`
- テストの名前に TC の番号を入れ、ネットワークなしで通す。通らなければ、FR-040 に合うようにコードを直す
- 変えないもの: `.ai/mvp.md`・`.ai/status.md`・`standards/`

## 受け入れ確認

- TC-111・TC-115 が `sh scripts/check.sh` から動き、通る
- `sh scripts/check.sh` が通る
