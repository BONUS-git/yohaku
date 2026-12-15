# YOH-037 段 4 定期項目と単発の予定を実装する
状態: open
M: M1
種類: 実装

## 目的

`.ai/roadmap.md` の M1 の段 4（FR-009〜FR-020・FR-035）と、段 1 の FR-006・FR-032・FR-033・FR-034 の定期項目の回の部分を
実装する。G-012 の境目のうち、今日の定期項目の回は実績（TC-015）を受け持つ。YOH-025 の子。

## 依存

- YOH-033（段 1）と YOH-036（段 3）の受け入れ確認を満たしていること（FR-019 は端末カレンダーの予定に金額を付けるため）
- YOH-030（段 4 の FR の TC）が done であること。それまでは実装に入らない
- 設計文書: `db.md`・`async.md` の ① ②・ADR 0003・ADR 0004・ADR 0006
- `.ai/roadmap.md` の M1 の「着手の前に済ませるチケット」の表の下の (a)（画面を作る前に `design/notes.md` とモック `design/mock/a-paper-gray/` を読む）
- モック `design/mock/a-paper-gray/recurring.html`（定期項目の一覧と回の履歴。タブ「定期項目」）
- モック `design/mock/a-paper-gray/recurring-new.html`（定期項目を足す・終える・消す。カードの引き落としの案内）

## 受け持つ TC

TC-015・TC-026・TC-029・TC-031・TC-056・TC-057・TC-058・TC-059・TC-060・TC-061・TC-062・TC-063・TC-064・TC-065・TC-066・TC-067・TC-068・TC-069・TC-070・TC-071・TC-072・TC-073・TC-074・TC-075・TC-076・TC-077・TC-078・TC-079（`.ai/tests/test-plan.md`）

## 範囲

- 定期項目の登録・編集・終了、表示時に回を求める作り、回の修正とスキップ、変更・削除の前の今日以前の回の保存（ADR 0003）、
  単発の予定、予定に金額を付ける

## 受け入れ確認

- 受け持つ TC の「自動」のすべてが `sh scripts/check.sh` から動いて通る
- 定期項目の経路の守り（`security.md` の「経路ごとの断る条件と流量の上限」: 名前 100 字・金額の上限）が TC で確かめられている
- `report.md` の「動作確認」に、流れの 3・5・7 を iOS と Android の両方でネットワークなしで通した記録がある
- `sh scripts/check.sh` が通る
