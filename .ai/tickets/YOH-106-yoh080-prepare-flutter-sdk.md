# YOH-106 YOH-080 の前提: prepare.sh が Flutter の SDK を決まった版で用意する
状態: done
M: M1
種類: 基盤構築

## 目的
YOH-080（段 1 の最初の子）の実装が 2 回続けて止まった（`retros.md` の「YOH-080 の 2 回」）。1 回目は
`sh scripts/prepare.sh` が「flutter: 版が app/.flutter-version と違う: 出力なし」で止まり、2 回目はジョブの中で
`sh scripts/prepare.sh` が権限で断られた。同じ日に、Bash の `flutter --version` が権限で断られたこともあった。
ジョブの環境の `flutter` は、見つからないか、何も出力しない（`gaps.md` の G-044）。
ジョブの新しい worktree で、Flutter がないか版が違うときにも `scripts/prepare.sh` が止まらず、`app/.flutter-version` の版の
SDK を用意できるようにする。YOH-080 の前提で、段 1 の子（YOH-080〜YOH-086）がここで止まっている。

## 依存
- 前に要るもの: なし
- 設計文書: `.ai/environment.md` の §1「版の固定の方針」と §2「準備と動かし方」・`.ai/gaps.md` の G-044

## 受け持つ TC
`TC-105`（`.ai/tests/test-plan.md`）

## 範囲
- `scripts/prepare.sh`: `app/.flutter-version` があるとき、PATH の `flutter` を次の順に確かめる。どれも原因を分けた文を出す。
  - 見つからない
  - ファイルの権限で動かない（実行ビット・`bin/cache/` への書き込み）
  - 出力がない
  - 版が `.flutter-version` と違う
  どれかなら、その版の stable の SDK をレポジトリの中の `.flutter-sdk/` に入れ、以降の `prepare.sh` と `check.sh` はそれを使う
  （`.flutter-sdk/flutter/bin` を PATH の先頭に置く）。入れ方は、Flutter の公式の配布の一覧（`releases_<os>.json`）から
  その版の stable を選び、取って、SHA-256 を照らし、展開する。`.flutter-sdk/` に同じ版がすでにあれば取らない。
  取れないか SHA-256 が合わなければ、理由を書いて 1 で終わる。`.flutter-version` がないときは今のまま（TC-093）
- ジョブの道具の断り（Bash が生の `flutter --version` を権限で断った）は台本が動く前に起きるので、`prepare.sh` は見分けられない。
  この種類は、ジョブが `flutter` を直接動かさず `sh scripts/prepare.sh`・`sh scripts/check.sh` を通して使うことで避ける
  （`environment.md` の §2 にこの決まりを書く）。`.flutter-sdk/` の SDK が実行ビットや書き込みの権限で動かないときは、
  その原因を分けた文で書いて 1 で終わる
- `.gitignore`: `.flutter-sdk/` の行を足す（名前は `[assumed]`。`.pub-cache/` と同じ並び）
- `scripts/test_prepare_flutter_sdk.sh`（TC-105）を足し、`scripts/check.sh` から動かす。ネットワークなしで、偽の配布の一覧と偽の
  アーカイブを `file://` で渡して確かめる
- `.ai/environment.md` の §1・§2 と「マスターが用意するもの」の前置き: 準備が `.flutter-sdk/` に SDK を用意する手順を同じ書き方に直す
  （表の 5 列は変えない）
- `app/.flutter-version` の版が公式の一覧に実在するかを確かめ、実在しなければその事実を変更の説明に書く
- 変えない: `app/` の中身・`.github/`・YOH-080 の範囲（`app/` の骨組みと `.flutter-version` を作ること）

## 受け入れ確認
- `scripts/prepare.sh` に、`flutter` が無いときの分岐と、取得した SDK の置き場（`.flutter-sdk/`）がある
- `.gitignore` に `.flutter-sdk/` の行がある
- `.ai/environment.md` の §2「準備と動かし方」に、`.flutter-sdk/` に SDK を用意する手順が書かれている
- TC-105 が `sh scripts/check.sh` から動いて通る
- `sh scripts/check.sh` が通る
