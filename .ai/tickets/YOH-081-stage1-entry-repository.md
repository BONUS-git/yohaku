# YOH-081 段 1 エントリの保存を作る
状態: done
M: M1
種類: 実装
担当: ジョブ
親: なし
依存: YOH-080・YOH-092

## 目的

段 1 の FR-001〜FR-008 のうち、エントリの保存の機能（`entries` の表・`EntryRepository`・入力の確かめ・状態の判定・
「手入力で保存する」操作）を作る。G-012 の境目のうち、今日と明日の境目（FR-005）を受け持つ。画面は作らない。YOH-033 の子。

## 依存

- 前に要るもの: `roadmap.md` の「段 1 の子チケット」の表の、YOH-081 の行の「前に要るもの」が done
- 設計文書: `db.md`・`api.md`・`async.md`・`security.md`（「経路ごとの断る条件と流量の上限」「端末内の保存」）・ADR 0001・ADR 0003・ADR 0004

## 受け持つ TC

TC-007・TC-008・TC-009・TC-010・TC-012・TC-013・TC-016・TC-017・TC-018・TC-021・TC-022・TC-094・TC-133・TC-134・TC-135（`.ai/tests/test-plan.md`）

## 範囲

- `entries` の表と `EntryRepository`、入力の確かめ（金額・利用先・メモ）、状態の判定（今日以前は実績・明日以後は予定。G-012）
- 手入力の発生元を作るときの日付で分ける: 明日以後なら `one_off`（FR-018 の手入力の入口）、今日以前なら `manual`。
  作ったあとで日付を編集しても変えない（`api.md` の「手入力で保存する」。TC-016。段 4 の YOH-037 が TC-071 で確かめる）
- DB ファイルは、`AppDataDirectory.ensure`（`app/lib/app_data_directory.dart`。YOH-080）が作ったディレクトリの下に置く。
  既定のドキュメントのディレクトリなど、ほかの場所に置かない（OS のバックアップから外す印を付けるため。
  `security.md` の「OS のバックアップ」・ADR 0008。TC-133）
- 値はパラメータで渡す（`security.md` の「LLM と OCR の結果に任せない決まり」。TC-018）
- DB を開くたびに `PRAGMA journal_mode = WAL`・`PRAGMA foreign_keys = ON`・ `PRAGMA secure_delete = ON` にする（`db.md` の「置き場所と共通の決まり」。TC-094）

## 受け入れ確認

- 受け持つ TC のすべてが `sh scripts/check.sh` から自動で動いて通る
- 手入力の経路の守り（`security.md` の「経路ごとの断る条件と流量の上限」: 金額 1〜9,999,999,999 円・利用先 100 字・メモ 1,000 字）が
  TC-021・TC-022 で確かめられている
- `security.md` の「端末内の保存」の `secure_delete` が TC-094 で確かめられている
- DB の置き場が `AppDataDirectory.ensure` の返すディレクトリの下であることが TC-133 で確かめられている
- `sh scripts/check.sh` が通る
