# YOH-083 段 1 手入力の画面を作る
状態: done
M: M1
種類: 実装
担当: ジョブ
親: なし
依存: YOH-082

## 目的

段 1 の FR-004・FR-031 の手入力の画面（`entry.html`）を作る。保存は YOH-081 の「手入力で保存する」操作を呼ぶ。YOH-033 の子。

## 依存

- 前に要るもの: `roadmap.md` の「段 1 の子チケット」の表の、YOH-083 の行の「前に要るもの」が done
- `roadmap.md` の「着手の前に済ませるチケット」の表の下の (a)（画面を作る前に `design/notes.md` とモック `design/mock/a-paper-gray/` を読む）
- モック `design/mock/a-paper-gray/entry.html`（手入力）
- `design/notes.md` の「守ること」「デザインの決まり」「配色」「文字」「余白」
- 設計文書: `api.md`（「手入力で保存する」）・`security.md`（「経路ごとの断る条件と流量の上限」）

## 受け持つ TC

TC-011・TC-019・TC-020・TC-139（`.ai/tests/test-plan.md`。TC-139 は画面と入力の確かめの部品）

## 範囲

- 手入力の画面（金額・種別・日付・利用先・メモ）。日付の既定は、日付を選ばずに始めると今日、月表示の日付から始めるとその日
- 月表示（YOH-082）から手入力の画面を開く入口「手で入れる」（G-074）。入口の目印は `month-manual-entry`。入力欄の目印 `amount-input`・`payee-input`・`save-entry`（`tests/test-plan.md` の「仮想端末の流れが押す目印」）を付ける
- 保存の前に、入力の確かめ（YOH-081）を必ず通す。外れた欄と理由をその場に出す

## 受け入れ確認

- 受け持つ TC のすべてが `sh scripts/check.sh` から自動で動いて通る
- 画面が保存の前に入力の確かめを必ず通すこと（確かめを通さずに `EntryRepository` へ書く経路がない）が、テストで確かめられている
- `sh scripts/check.sh` が通る
