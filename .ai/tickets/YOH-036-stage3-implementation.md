# YOH-036 段 3 カレンダーの予定を実装する
状態: open
M: M1
種類: 実装
担当: ジョブ

## 目的

`.ai/roadmap.md` の M1 の段 3（FR-021〜FR-024）と、段 1 の FR-032・FR-033 の予定の表示の部分を実装する。ここで中心の体験が
端から端まで通る。YOH-025 の子。

## 依存

- 前に要るもの: YOH-034・YOH-030 が done か受け入れ確認を満たしている（YOH-034 は段 2、YOH-030 は段 3 の FR の TC `[assumed]`）
- `roadmap.md` の M1 の「着手の前に済ませるチケット」の表の下の (e)（着手の前に範囲の画面と機能を数え、2 つ以上なら先に子に分ける）
- 設計文書: `architecture.md`（差し替えられる予定の取得。NFR-012）・`security.md`（カレンダーの権限。NFR-005・NFR-006）・
  `api.md` の `EventSource`・ADR 0004
- `.ai/roadmap.md` の M1 の「着手の前に済ませるチケット」の表の下の (a)（画面を作る前に `design/notes.md` とモック `design/mock/a-paper-gray/` を読む）
- モック `design/mock/a-paper-gray/day.html`（日の詳細。段 3 は予定の表示・予定を作る・予定に金額を付けるときの権限の部分）
- モック `design/mock/a-paper-gray/settings.html`（設定の「表示するカレンダー」）。モックの文「許可は、ここで初めて求めます。」は
  直さず、実装の設定の文は `api.md` に合わせる `[assumed]`: カレンダーの許可は、設定の「表示するカレンダー」と日の詳細の
  「予定に金額を付ける」のうち先に使った所で求める（`api.md` の `EventSource`・`security.md` の「権限」）ので、設定の文は
  「ここで初めて」と言い切らない（`design/notes.md` の「守ること」の許可の行）

## 受け持つ TC

TC-025・TC-028・TC-046・TC-047・TC-048・TC-049・TC-050・TC-051・TC-052・TC-053・TC-054・TC-055（`.ai/tests/test-plan.md`）

## 範囲

- `EventSource` の両 OS の実装（iOS は EventKit、Android は CalendarContract を platform channel で呼ぶ）・表示するカレンダーの
  選択・月表示と日の一覧への予定の表示・OS 標準の予定の作成画面を開く入口
- カレンダーに書き込まない（FR-024）。`EventSource` のメソッドと両 OS のソースに書き込みの API がないことを確かめる点検を
  `scripts/check.sh` に足す（TC-050）

## 受け入れ確認

- 受け持つ TC の「自動」のすべてが `sh scripts/check.sh` から動いて通る
- カレンダーの経路の守り（`security.md` の「権限」: 断られたとき・取り消されたときに手入力と月表示が使える）が TC で確かめられている
- `report.md` の「動作確認」に、流れの 2 を iOS と Android の両方で通した記録と、段 2 で撮った支出と予定が同じ日に月表示に出た記録と、
  カレンダーの権限を許可しないときに手入力と月表示が使えた記録がある
- `sh scripts/check.sh` が通る
