# YOH-123 G-044 OQ-008 の答えに沿って、ジョブの中で Flutter SDK が動くと確かめて行を閉じる
状態: done
M: M1
種類: 持ち越しの整理
担当: ジョブ
親: なし
依存: YOH-106・YOH-164

## 目的
YOH-107（取り下げ）に代わって、`.ai/gaps.md` の G-044（暫定・M1）を閉じる。
閉じ方は「ジョブの中で `.flutter-sdk/` の SDK の `flutter --version` が動いたら、`environment.md` の表の版を確かめた値に直し、この行を『決定』にする」。
`app/.flutter-version` もこのチケットが置く。

## 依存
- 前に要るもの: `roadmap.md` の「着手の前に済ませるチケット」の表の、この行の「前に要るもの」が done（YOH-106 の done と、YOH-164 の done（マスターの用意: ジョブの PATH から Homebrew の Flutter を外す。OQ-008。`.ai/environment.md` の「マスターが用意するもの」の箇条書き）。2026-12-27 のジョブは Bash が `sh scripts/check.sh` だけに絞られ確かめられなかった。道具に断られたときは、秘書がこのワークツリーで `prepare.sh` を動かして確かめる。ADR 0010・OQ-006）
- 設計文書: `.ai/gaps.md` の G-044・`.ai/open-questions.md` の OQ-008・`.ai/environment.md` の §2「準備と動かし方」と「マスターが用意するもの」・`.ai/adr/0010-provision-flutter-sdk-in-worktree.md`

## 受け持つ TC
なし（ジョブの環境の確かめ。台本の点検の TC-105 は YOH-106 が受け持つ）

## 範囲
- OQ-008 の決定（ジョブの PATH から Homebrew の Flutter を外す。`prepare.sh` と ADR 0010 は変えない）のもとで確かめ、閉じる書き換えだけを受け持つ
- YOH-107 とのやり方の違い。`YOH-122-oq-flutter-sdk-job-env.md` の推測 (a)〜(d) を一つずつ確かめる形にする `[assumed]`
  - 始めに、`.flutter-sdk/` を置く前の PATH で `command -v flutter` が何も出さないことを確かめる。出たら done にせず、出た道を変更の説明に書く（PATH の用意はマスターの側。YOH-164）`[assumed]`
  - `.flutter-sdk/` がもとからないワークツリーで始める（推測 (c)）
  - `sh scripts/check.sh` の出力で、使われた flutter の道がワークツリーの中の `.flutter-sdk/flutter/bin` であり、Homebrew の道でないことを確かめる（推測 (a)(b)）
  - ジョブの道具が `prepare.sh` か点検を断ったら done にしない。断られた命令を変更の説明に書く（推測 (d)）
- `app/.flutter-version` を置く。`X.Y.Z` の 1 行で、公式の stable の一覧にある 3 系の版にする `[assumed]`。`app/` に置くのはこのファイルだけ
- `.ai/environment.md` の §2「ジョブの環境」の項を、`flutter --version` が動いたこと（確かめた日・版・ワークツリーの中の道）に書き直す（今の状態として書く）
- `.ai/environment.md` の「マスターが用意するもの」: Flutter SDK（ジョブ）の行の主版を確かめた値にする（表は 5 列のまま）
- `.ai/gaps.md` の G-044: 仕分けを「決定」にし、理由に `残りはない` と、どこで確かめたか（このチケット）を書く。出どころに YOH-123 を足す
- `.ai/deploy/readiness.md` の「ジョブの Flutter SDK」の行: 出どころに YOH-123 を足す（`check_readiness.sh` が通る形で）
- 変えないもの: `scripts/prepare.sh` の作り（YOH-106 の範囲）・`app/` の中身（`.flutter-version` のほか）・CI の Flutter SDK（別の gaps の行）・`.ai/mvp.md`

## 受け入れ確認
- `.ai/environment.md` §2 に、確かめた日・版・ワークツリーの中の `.flutter-sdk/flutter/bin` の道が書かれている
- `.ai/environment.md` の「マスターが用意するもの」の表の Flutter SDK（ジョブ）の行の主版が、確かめた版と合っている
- `app/.flutter-version` が `X.Y.Z` の 1 行で、表の主版と合う
- `.ai/gaps.md` の G-044 の行が「決定」で、理由に `残りはない` がある
- `.ai/deploy/readiness.md` の「ジョブの Flutter SDK」の行の出どころに YOH-123 がある
- `.ai/environment.md` §2 に、ジョブの中で `sh scripts/check.sh` が通ったことと、使われた flutter の道が `.flutter-sdk/flutter/bin` で Homebrew の道でないことが書かれている
- `.ai/environment.md` §2 に、`prepare.sh` の前のジョブの PATH に flutter がなかったことが書かれている
- `.ai/environment.md` §2 に、確かめを `.flutter-sdk/` がないワークツリーから始めたことと、ジョブの道具が `prepare.sh` や点検を断らなかったことが書かれている（断られたなら、このチケットは done にせず、断られた命令が変更の説明に書かれている）

## 取り下げ

取り下げ: 秘書（やり方を変えても 1 回の変更で進まなかった）。済んではいない。同じやり方で作り直さない（AUT-106）。
開き直すときは、この節を消す。
