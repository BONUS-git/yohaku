# YOH-039 段 5 書き出しと通しの確認を実装する
状態: open
M: M1
種類: 実装
担当: ジョブ

## 目的

`.ai/roadmap.md` の M1 の段 5（FR-036）を実装し、M1 の流れの 8 を通す。YOH-025 の子。

## 依存

- 前に要るもの: YOH-038・YOH-175 が done・YOH-033・YOH-034・YOH-035・YOH-036・YOH-037（段 1〜段 4 と G-024）の受け入れ確認を満たしている（YOH-038 は段 5 の FR の TC）
- `roadmap.md` の M1 の「着手の前に済ませるチケット」の表の下の (e)（着手の前に範囲の画面と機能を数え、2 つ以上なら先に子に分ける）
- 設計文書: `api.md` の「CSV」・`async.md` の ⑧・`security.md` の「個人情報の扱い」の「CSV」・ADR 0004
- `.ai/roadmap.md` の M1 の「着手の前に済ませるチケット」の表の下の (a)（画面を作る前に `design/notes.md` とモック `design/mock/a-paper-gray/` を読む）
- モック `design/mock/a-paper-gray/settings.html`（設定の CSV の書き出し。タブ「設定」）

## 受け持つ TC

TC-080・TC-081・TC-082・TC-083（`.ai/tests/test-plan.md`）。TC-084・TC-085・TC-124（手と仮想端末）は YOH-174（担当: マスター）が受け持つ

## 範囲

- 設定からの CSV の書き出し（7 列の組み立て・一時ファイル・OS の共有の画面に渡す）
- 数式の注入を防ぐ `'` の付け足しと、一時ファイルの `exports/` の後始末（`security.md` の「CSV」）
- 仮想端末の流れ（`e2e/TC-085-*.yaml`）が押す目印（`tests/test-plan.md` の「仮想端末の流れが押す目印」の共通と段 5）を画面に付ける

## 受け入れ確認

- 受け持つ TC の「自動」のすべてが `sh scripts/check.sh` から動いて通る
- CSV の経路の守り（`security.md` の「CSV」: 数式の注入を防ぐ・一時ファイルを消す・アプリが送らない）が TC で確かめられている
- 流れの 8 の画面の部品に、`tests/test-plan.md` の「仮想端末の流れが押す目印」（共通と段 5）が付いている（`report.md` の動作確認は YOH-174 が受け持つ）
- `sh scripts/check.sh` が通る
