# 0018 — ホストのテストは OS の SQLite を使う

- 状態: 採用
- 日付: 2026-12-29

## 背景

- drift が使う `sqlite3` の今の版（3.x）は、Dart のビルドの hook で SQLite のライブラリを作る。既定では、ビルドのときに
  GitHub の公開のファイルを取りに行く（`doc/hook.md`）。そのままだと `flutter test` がネットワークに出て、`check.sh` がネットワークなしで通らない。
- `hooks.user_defines.sqlite3.source` は OS ごとの分け方ができ、`system`（OS の SQLite を探す）にできる。

## 決定

`app/pubspec.yaml` の `hooks.user_defines.sqlite3.source` を、`macos: system`・`linux: system`・`default: sqlite3` にする。
ホスト（開発機・CI・ジョブ）のテストは OS の libsqlite3 を使い、Android・iOS のアプリは今までどおり同梱のライブラリ（`sqlite3`。取りに行くのは端末向けのビルドのときだけ）を使う。
暗号の版（`sqlite3mc`・`sqlcipher`）は選ばない（ADR 0007）。

## 理由

- ホストのテストがネットワークなしで動く
- テストが確かめるのは、PRAGMA・CHECK・パラメータの渡し方・消した行の上書き。OS の SQLite でも同じ SQL の決まりで動く

## 代わりの案（選ばなかった理由）

| 案 | 選ばなかった理由 |
|---|---|
| 既定のまま（ビルドのときに取る） | `check.sh` がネットワークに出る |
| ライブラリをレポジトリに入れる | 大きなバイナリを公開のレポジトリに入れ、版の更新も手で行う |

## 影響

- CI とジョブの環境に OS の libsqlite3 が要る。Linux では `sqlite3` が `dlopen("libsqlite3.so")` で版なしの名前を読むので、実行用の `libsqlite3.so.0` だけでは足りず、開発用の部品（libsqlite3-dev）が要る（`environment.md` の「マスターが用意するもの」の表）
- OS の SQLite の版と設定は、端末に同梱するものと違うことがある。端末での動き（同梱の SQLite での PRAGMA・消した行の上書き）は、実機の確かめ（YOH-086）で見る
- iOS のプライバシー申告（G-072）: `sqlite3` の部品（3.9.4）には `PrivacyInfo.xcprivacy` がない（取得済みの部品の中を検索して確かめた。hook のコンパイルの定義は、同梱のライブラリが端末向けのビルドのときにだけ取られるので見られなかった）。
  SQLite の unix の VFS（`os_unix.c`）はシステムコールの表に `stat`・`fstat`・`lstat` を持ち、どの設定でも組み込まれ、データベース・ジャーナル・WAL の大きさや属性を読む。
  Apple の一覧ではこれは FileTimestamp で、理由は `C617.1`（アプリのコンテナの中のファイルの時刻・大きさ・属性）。部品にマニフェストがないので、アプリの `PrivacyInfo.xcprivacy` が代わりに申告する
- `statfs`・`fstatfs`（`unixOpen` と autolock の判定でファイルシステムの種類を見る）は DiskSpace の関数。SQLite の `os_unix.c` は、ビルドで指定がなければ `__APPLE__` のとき `SQLITE_ENABLE_LOCKING_STYLE` を 1 にするので、iOS 向けのビルドにも入る見込みが高い。部品の hook が `SQLITE_ENABLE_LOCKING_STYLE=0` で組むかは未確認 `[assumed]`。空きの容量を見る使い方ではなく、DiskSpace の理由の符号（`E174.1`・`85F4.1`・`7D9E.1`・`B728.1`）のどれにも当たらないので、合わない理由は申告しない。
  警告が出たときの手は、申告ではなく、ビルドの定義で `SQLITE_ENABLE_LOCKING_STYLE=0` にして `statfs`・`fstatfs` を外すこと（`security.md`・G-072 も同じ）。警告の有無は YOH-181（マスターがアーカイブの審査の警告 ITMS-91053 など、DiskSpace の申告漏れを含めて見る）で確かめる
- 同梱の SQLite はパブリックドメインで、表示の文は要らない（`architecture.md` の「ライセンスの表示」）
