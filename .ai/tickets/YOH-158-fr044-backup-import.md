# YOH-158 FR-044 バックアップの読み込み（断る条件・置き換え・古い版・TC-118〜TC-120）を作る
状態: open
M: M2
種類: 実装
担当: ジョブ
親: なし

## 目的

- FR-044・REQ-150 のうち、バックアップのファイルを新しい端末で読み込む側を実装する。設計は ADR 0014 と `db.md` の「バックアップのファイル」・`api.md` の「バックアップ（FR-044）」・`async.md` の ⑩。
- TC-118・TC-119・TC-120 を受け持つ。

## 依存

- 前に要るもの: YOH-157 が done（`BackupCipher`・`StorageInfo`・バックアップの形のドメインの関数・ZIP の書き込みができている）

## 範囲

- `BackupFilePicker`（抽象クラス・偽物・iOS の `UIDocumentPickerViewController` と Android の `ACTION_OPEN_DOCUMENT` の実装。権限を宣言しない）
- 圧縮なしの ZIP64 を読む部品（純粋な Dart）。名前・形・大きさ・CRC・画像の先頭のバイトの確かめを持つ
- `BackupRepository.stage`・`BackupRepository.replaceAll`、`ImageStore.replaceAll`（iOS の `NSURLIsExcludedFromBackupKey` の付け直しを含む）
- 操作「バックアップを調べる」「バックアップで置き換える」と、設定の読み込みの画面（パスワード・件数の確認・理由の 3 種類）
- 古い版のバックアップは、`app/drift_schemas/` の版ごとの形の一時の SQLite に入れ、`onUpgrade` の手順で今の版に移す
- 書き出し側（暗号・ファイルの形・`StorageInfo`）は YOH-157 の範囲
- 変えないもの: `.ai/mvp.md`・`.ai/status.md`・`standards/`

## 受け入れ確認

- TC-118・TC-119・TC-120 が `sh scripts/check.sh` から動き、通る
- `security.md` の「経路ごとの断る条件と流量の上限」のバックアップの読み込みの断る条件 5 つ（形式が違う・版が新しい・パスワードが違う・壊れている・空きが足りない）を、TC-118 のテストが 1 つずつ確かめている（どれも今のデータと画像が変わらず、理由の文が条件ごとに違う）
- 同じ節の流量の上限（ファイル全体・ZIP のエントリの数・表の JSON・表の行・画像 1 枚）を、TC-118 のテストが確かめている
- `environment.md` の「バックアップの確かめの置き場所と回し方」の置き場（`app/test/backup/`）にテストがあり、偽の値だけを使っている
- `db.md` の「既にあるデータとの扱い」（すべて置き換える・確認を求める・`visible_calendars` の読み方・`event_links` を残す）を TC-119 のテストが確かめている
- `sh scripts/check.sh` が通る
