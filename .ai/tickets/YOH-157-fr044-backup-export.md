# YOH-157 FR-044 バックアップの書き出し（暗号・ファイルの形・TC-117・TC-121）を作る
状態: open
M: M2
種類: 実装
担当: ジョブ
親: なし

## 目的

- FR-044・REQ-150 のうち、バックアップのファイルを作る側を実装する。設計は ADR 0014 と `db.md` の「バックアップのファイル」・`api.md` の「バックアップの差し替え口（FR-044）」と「バックアップ（FR-044）」・`async.md` の ⑨。
- TC-117・TC-121 を受け持つ。

## 依存

- 前に要るもの: `roadmap.md` の M1 の表のチケットがすべて done（M1 の受け入れ条件を満たしている）。YOH-155 が done（アプリ名の定数 `app_name.dart` ができている。TC-112 が通る）

## 範囲

- `app_name.dart` に `backupFileName(日付)` を足す
- `BackupCipher`（抽象クラス・偽物・iOS の CryptoKit と CommonCrypto の実装・Android の `javax.crypto` の実装）。`pubspec` に暗号の部品を足さない
- `StorageInfo`（抽象クラス・偽物・両 OS の実装）。iOS の空きの API を使うので、同じ変更で `PrivacyInfo.xcprivacy` に `NSPrivacyAccessedAPICategoryDiskSpace` の理由 `E174.1` を足し、TC-102 を通す
- ドメインの関数「バックアップの形」（見出し・nonce と AAD・最後の区切りの判定・manifest・ZIP の名前と形・パスワードの確かめ・断る条件の型と理由の文）。読み込み側が使う分も、ここで作る
- 圧縮なしの ZIP64 を書く部品（純粋な Dart）と、`BackupRepository.readAll`・`ImageStore.read`
- 操作「バックアップを書き出す」と、設定の書き出しの画面（パスワードを 2 回入れさせ、忘れると戻せないことを伝える）。`exports/` の後始末は CSV と同じ
- 実機で動かす `app/integration_test/backup_cipher_test.dart`（PBKDF2-HMAC-SHA256 と AES-256-GCM の既知の値。実機での確かめは TC-122）
- 読み込み側（調べる・置き換える）は、このチケットの範囲の外
- 変えないもの: `.ai/mvp.md`・`.ai/status.md`・`standards/`

## 受け入れ確認

- TC-117・TC-121 が `sh scripts/check.sh` から動き、通る
- `security.md` の「バックアップのファイル」のパスワードの扱い（保存しない・ログに出さない・書き出すたびに必須）を、TC-121 のテストで確かめている
- `security.md` の「ストアの審査の申告」の空きの API の理由 `E174.1` が `PrivacyInfo.xcprivacy` にあり、TC-102 が通る
- `pubspec.lock` に暗号の部品がなく、TC-104 が通る
- `sh scripts/check.sh` が通る
