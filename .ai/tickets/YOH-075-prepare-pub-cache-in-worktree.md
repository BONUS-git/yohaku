# YOH-075 段 1 の準備: prepare.sh で Flutter の依存の置き場をワークツリーの中にする
状態: done
M: M1
種類: 基盤構築

## 目的
YOH-033（段 1 の実装）が 2 回失敗した。1 回目は `sh scripts/prepare.sh` の途中で、ホームの下にある pub のキャッシュの
ディレクトリを作れずに止まった（OS のエラー。ジョブの環境ではホームの下に書き込めない）。2 回目は変更が作られなかった。
段 1 の実装の前に、ジョブごとの新しい worktree の中だけで依存を入れられるようにする。

## 依存
- 前に要るもの: なし
- 設計文書: `.ai/environment.md` の §2「準備と動かし方」・`.ai/gaps.md` の G-025

## 受け持つ TC
`TC-093`（`.ai/tests/test-plan.md`）

## 後に続くもの
- 段 1 の最初の子 YOH-080 と、親の YOH-033（`.ai/roadmap.md` の M1 の「着手の前に済ませるチケット」の表にこのチケットがあり、
  YOH-080 の前に要るものはその表がすべて done）。このチケットは YOH-080 も YOH-033 も待たない

## 範囲
- `scripts/prepare.sh`: レポジトリの根に移ったあと、すべての対象（引数なし・`ocr-samples`）の前で
  `PUB_CACHE` をレポジトリの中の `.pub-cache/` に向けて export し、ディレクトリを作る `[assumed]`（名前は `.pub-cache/`）。
  パスは実行時に求め（`$(pwd)/.pub-cache`）、利用者名を含む絶対パスを書かない。`app/pubspec.yaml` があるときの
  `flutter pub get` は、この `PUB_CACHE` で動き、ホームの下に書かない（`app/` は Flutter のアプリなので
  単体の `dart pub get` には切り替えない。flutter がなければ「Flutter SDK がない」の文を出して 0 で終わる）
- `scripts/check.sh`: 同じ `PUB_CACHE`（レポジトリの中の `.pub-cache/`）を export する。`flutter test --no-pub` を足すのは YOH-080
- `.gitignore`: `.pub-cache/` の行を足す
- `.ai/environment.md` の §2「準備と動かし方」: 依存の置き場がレポジトリの中の `.pub-cache/`（`PUB_CACHE`）で、`prepare.sh` と
  `check.sh` が同じ置き場を使い、ホームの下に書かないことを書く（今の状態の書き方で）
- Flutter や Dart がほかにホームの下に書く（設定・利用の統計）ことで準備が止まるときは、その置き場も環境変数でレポジトリの
  中に向け、`.gitignore` と environment.md の同じ節に書く `[assumed]`。今は `app/pubspec.yaml` がなく Flutter を呼ばないので、
  設定や利用の統計で準備が止まることは起きていない。そのため、それらの置き場は向けていない。`pub get` を初めて動かすときに確かめて向けることは
  `.ai/gaps.md` の G-025 の (a) に足してあり、YOH-080 が受け持つ
- 変えない: アプリの機能のコード（`app/` の Dart）・`.github/`・G-025 の (a)〜(c) のうち YOH-080 が受け持つ部分

## 受け入れ確認
- `scripts/prepare.sh` に `PUB_CACHE` をレポジトリの中の `.pub-cache/` に向ける行がある
- `scripts/check.sh` が同じ置き場（`.pub-cache/`）を `PUB_CACHE` に使う
- `.gitignore` に `.pub-cache/` の行がある
- `.ai/environment.md` の §2「準備と動かし方」に `.pub-cache/`（`PUB_CACHE`）が書かれている
- `sh scripts/prepare.sh` と `sh scripts/check.sh` が、ネットワークありで一度動かしたあとの再実行で通る
