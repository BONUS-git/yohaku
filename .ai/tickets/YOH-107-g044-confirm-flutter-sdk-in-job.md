# YOH-107 G-044 ジョブの中で `.flutter-sdk/` の Flutter SDK が動くと確かめて行を閉じる
状態: open
M: M1
種類: 持ち越しの整理
担当: ジョブ

## 目的
`.ai/gaps.md` の G-044（暫定・M1）を閉じる。ジョブの PATH の Flutter SDK は `bin/cache/` に書けず動かない。
暫定の扱いとして、YOH-106 が `scripts/prepare.sh` に `.flutter-sdk/` へ版の SDK を用意させる。
G-044 の閉じ方は「ジョブの中で `.flutter-sdk/` の SDK の `flutter --version` が動いたら、`environment.md` の表の版を
確かめた値に直し、この行を『決定』にする」。YOH-106 は台本を作るだけで、この確かめと閉じる書き換えは受け持たない。
このチケットはそれを受け持つ。

## 依存
- 前に要るもの: YOH-106 が done で、`app/.flutter-version` がある（`.flutter-sdk/` の SDK を確かめられる最小の条件）。OQ-006 の答えが出て、ジョブで `sh scripts/prepare.sh` が動く（`open-questions.md` の OQ-006。要回答）
- 設計文書: `.ai/gaps.md` の G-044・`.ai/environment.md` の §2「準備と動かし方」と「マスターが用意するもの」

## 受け持つ TC
なし（ジョブの環境の確かめ。台本の点検の TC-105 は YOH-106 が受け持つ）

## 範囲
- 分け方: `environment.md` §2 の `flutter test --no-pub` の項を書き直すのはこのチケット。YOH-080 は `check.sh` が通ることだけを受け持つ。
  YOH-080 の done は待たず、SDK が動かないときの扱い（下）もこのチケットが受け持つ
- ジョブの新しい worktree で `sh scripts/prepare.sh` を動かし、`.flutter-sdk/flutter/bin/flutter --version` の出力（版・channel）を
  `sh scripts/check.sh` を通して確かめる（ジョブは `flutter` を直接動かさない。`environment.md` §2）。
  `flutter pub get` の再実行と `flutter test --no-pub` が `check.sh` の中で通ることも確かめる
- `.ai/environment.md` §2 の「ジョブの環境」の項（`flutter test --no-pub` の項、「そのあと YOH-080 で確かめる」を含む）:
  「`.flutter-sdk/` の SDK が動くと確かめられるまで（G-044）確かめられない」を、
  確かめた日・版・結果に書き直す（今の状態として書き、経緯は足さない）
- `.ai/environment.md` の「マスターが用意するもの」: Flutter SDK（ジョブ）の行の主版を確かめた値にする（表は 5 列のまま）。
  前置きの `[assumed]` から、確かめた Flutter SDK の主版を外す。前置きの「ジョブの PATH の Flutter SDK は動かないので…」の文を今の状態に合わせる
- `.ai/gaps.md` の G-044: 仕分けを「決定」にし、理由に `残りはない` と、どこで確かめたか（このチケット）を書く。出どころに YOH-107 を足す
- `.ai/deploy/readiness.md` の「ジョブの Flutter SDK」の行: 出どころに YOH-107 を足す（`check_readiness.sh` が通る形で）
- 動かないとき（`.flutter-sdk/` の SDK が権限などで動かない、またはジョブの道具が `sh scripts/prepare.sh` 自体を断る）: このチケットは done にしない。分かった原因を G-044 の理由に書く。
  マスターに聞く論点は、ジョブで `sh scripts/prepare.sh` を許すか（SDK を取るネットワークと `bin/cache/` への書き込みを含む）で、
  `.ai/open-questions.md` の OQ-006（要回答。`- 止める M: M1`）にすでにある。新しく立てず、答えを待つ
- 変えないもの: `scripts/prepare.sh` の作り（YOH-106 の範囲）・`app/` の中身・CI の Flutter SDK（別の gaps の行）・`.ai/roadmap.md`・`.ai/mvp.md`

## 受け入れ確認
- `.ai/environment.md` §2 に、ジョブの中で `.flutter-sdk/` の SDK の `flutter --version` が動いたことが、確かめた日と版とともに書かれている
- `.ai/environment.md` の「マスターが用意するもの」の表の Flutter SDK（ジョブ）の行の主版が、確かめた版と合っている
- `.ai/gaps.md` の G-044 の行が「決定」で、理由に `残りはない` がある
- `sh scripts/check.sh` が通る（`flutter test --no-pub` を含む）
