# 図: バックアップの書き出しと読み込みの順（シーケンス）

- FR: FR-044
- ADR: 0008, 0011, 0014
- 確かめた M: なし（M2 の設計。確かめるのは TC-117〜TC-122）

対応する文書は `db.md` の「バックアップのファイル」と「バックアップの一時ファイル」「バックアップの読み込みの一時の領域」、`api.md` の「バックアップの差し替え口（FR-044）」と「バックアップ（FR-044）」、
`async.md` の ⑨・⑩、`security.md` の「バックアップのファイル」。名前は `api.md` の差し替え口・操作にそろえる。
画面は操作だけを呼び、DB に触るのは `BackupRepository` だけ。鍵は `BackupCipher` の OS の側にあり、Dart には控えの番号だけが来る。
どの断る条件でも、今のデータと画像は変わらない。

書き出し（⑨）:

```mermaid
sequenceDiagram
    autonumber
    actor U as 利用者
    participant UI as 画面（書き出し）
    participant UC as 操作（usecase）
    participant D as ドメインの関数
    participant SI as StorageInfo
    participant BR as BackupRepository
    participant IS as ImageStore
    participant BC as BackupCipher
    participant ST as ShareTarget

    U->>UI: 書き出す（パスワードを 2 回入れる）
    UI->>UC: バックアップを書き出す
    UC->>D: パスワードの確かめ（8〜256 字・2 回が同じ）
    D-->>UC: 通る／断る（画面で直せる）
    UC->>UC: exports/ を空にする
    UC->>SI: freeBytes
    SI-->>UC: 空き（足りなければ「空きが足りない」で終わる）
    UC->>BR: readAll（1 つの読み取りのトランザクション）
    BR-->>UC: 4 つの表の全行
    UC->>IS: read（画像を 1 枚ずつ）
    UC->>UC: 平文の ZIP を exports/ に作る（manifest・表の JSON・images/）
    UC->>BC: randomBytes（塩・nonce の頭）
    UC->>BC: openKey（パスワード・塩・反復 600,000）
    BC-->>UC: 鍵の控え
    UC->>BC: seal（鍵の確かめの印と、1 MiB ごとの区切り）
    UC->>UC: 平文の ZIP を消す
    UC->>BC: close
    UC->>ST: shareFile（yohaku-backup-YYYYMMDD.yohaku）
    ST-->>UC: 戻る
    UC->>UC: 暗号化したファイルを消す
```

読み込み（⑩）:

```mermaid
sequenceDiagram
    autonumber
    actor U as 利用者
    participant UI as 画面（読み込み）
    participant UC as 操作（usecase）
    participant D as ドメインの関数
    participant FP as BackupFilePicker
    participant SI as StorageInfo
    participant BC as BackupCipher
    participant BR as BackupRepository
    participant IS as ImageStore

    U->>UI: 読み込む
    UI->>UC: バックアップを調べる
    UC->>UC: restore/ を空にする
    UC->>FP: pick（restore/ に写す）
    FP-->>UC: 写したファイル／取りやめ／使えない／書けない
    UC->>D: 見出しの確かめ（識別子・形式の版・反復の回数）
    D-->>UC: 通る／形式が違う／版が新しい
    UC->>SI: freeBytes（ファイルの大きさの 2 倍 + 64 MiB）
    SI-->>UC: 足りなければ「空きが足りない」
    UI->>U: パスワードを求める
    U->>UI: パスワード
    UC->>BC: openKey
    BC-->>UC: 鍵の控え
    UC->>BC: open（鍵の確かめの印）
    BC-->>UC: 違えば「パスワードが違う」（入れ直せる）
    UC->>BC: open（区切りごと）
    BC-->>UC: 平文／開けない（壊れている）
    UC->>BC: close
    UC->>D: ZIP の名前・形・大きさ・CRC・画像の先頭のバイトの確かめ
    D-->>UC: 通る／壊れている
    UC->>BR: stage（版ごとの形の一時の SQLite に入れ、今の版へ移す。行の確かめ・件数と金額の合計の照合）
    BR-->>UC: 件数／壊れている／版が新しい
    UC-->>UI: 件数と書き出した日時
    UI->>U: 「今のデータはすべて置き換わります」
    alt やめる
        U->>UI: やめる
        UC->>UC: restore/ を消す（今のデータは変わらない）
    else 置き換える
        U->>UI: 置き換える
        UI->>UC: バックアップで置き換える
        UC->>BR: replaceAll（1 トランザクション。確定後に WAL を切り詰める）
        BR-->>UC: 成功（失敗したら戻り、画像には触れない）
        UC->>IS: replaceAll（images/ を入れ替え、pending/ を空にし、iOS は除外を付け直す）
        UC->>UC: .bak を消し、restore/ を消す
        UC-->>UI: 完了
    end
```
