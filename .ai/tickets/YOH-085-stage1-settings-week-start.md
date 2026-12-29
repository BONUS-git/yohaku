# YOH-085 段 1 設定の週の始まりを作る
状態: done
M: M1
種類: 実装
担当: ジョブ
親: なし
依存: YOH-082・YOH-119・YOH-120

## 目的

段 1 の FR-032 のうち、設定（`settings.html`）の週の始まり（日曜か月曜）の部分を作る。ほかの設定（表示するカレンダー・CSV・
自動削除）は範囲の外。YOH-033 の子。

## 依存

- 前に要るもの: YOH-119・YOH-120 が done・`roadmap.md` の「段 1 の子チケット」の表の、YOH-085 の行の「前に要るもの」が done
- `roadmap.md` の「着手の前に済ませるチケット」の表の下の (a)（画面を作る前に `design/notes.md` とモック `design/mock/a-paper-gray/` を読む）
- モック `design/mock/a-paper-gray/settings.html`（設定。段 1 は週の始まり（FR-032）の部分）
- `design/notes.md` の「守ること」「デザインの決まり」「配色」「文字」「余白」
- 設計文書: `db.md`（`settings`）・`api.md`

## 受け持つ TC

TC-024・TC-107・TC-108・TC-141（`.ai/tests/test-plan.md`。TC-141 は設定の画面と下の操作の帯の部品）。
TC-024 は REQ-127（`gaps.md` の G-076）も確かめる

## 範囲

- `settings` の `week_start`（なければ日曜から。`monday` で月曜から）の保存と読み出し、設定の画面の選択、月表示への反映
- 月表示（YOH-082）と設定をつなぐ下の操作の帯（G-074）。目印 `tab-month`・`tab-settings` を付ける（`tab-recurring` は YOH-037）
- 設定の画面とタブに外部のサービスとつなぐ設定や入口を置かない（REQ-020。TC-107）
- 画面と設定の項目は FR にあるものだけにする（REQ-022。TC-108）

## 受け入れ確認

- TC-024・TC-107・TC-108・TC-141 が `sh scripts/check.sh` から自動で動いて通る
- `sh scripts/check.sh` が通る
