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
このチケットはそれを受け持つ。`app/.flutter-version` もこのチケットが置く。

## 依存
- 前に要るもの: YOH-106 が done。OQ-006 の答えが出る（`open-questions.md` の OQ-006。要回答）。ジョブが `sh scripts/prepare.sh` を断られても止めず、秘書が動かす（ADR 0010）。`roadmap.md` の「着手の前に済ませるチケット」の表の行 18
- 設計文書: `.ai/gaps.md` の G-044・`.ai/environment.md` の §2「準備と動かし方」と「マスターが用意するもの」

## 受け持つ TC
なし（ジョブの環境の確かめ。台本の点検の TC-105 は YOH-106 が受け持つ）

## 範囲
- 分け方: このチケットは表の行 18 で、YOH-080 は表がすべて done になってから出す。
  `flutter pub get` と `flutter test --no-pub` の確かめは YOH-080 が受け持つ。SDK が動かないときの扱い（下）はこのチケットが受け持つ
- `app/.flutter-version` を置く。`X.Y.Z` の 1 行で、公式の stable の一覧にある 3 系の版にする `[assumed]`。`app/` に置くのはこのファイルだけ
- ジョブの新しい worktree で `sh scripts/prepare.sh` を動かし、`.flutter-sdk/flutter/bin/flutter --version` の出力（版・channel）を
  `sh scripts/check.sh` を通して確かめる（ジョブは `flutter` を直接動かさない。`environment.md` §2）
- `.ai/environment.md` §2 の「ジョブの環境」の項:
  「`.flutter-sdk/` の SDK が動くと確かめられるまで（G-044）確かめられない」を、
  `flutter --version` が動いたこと（確かめた日・版・結果）に書き直す（今の状態として書き、経緯は足さない）
- `.ai/environment.md` の「マスターが用意するもの」: Flutter SDK（ジョブ）の行の主版を確かめた値にする（表は 5 列のまま）。
  前置きの `[assumed]` から、確かめた Flutter SDK の主版を外す。前置きの「ジョブの PATH の Flutter SDK は動かないので…」の文を今の状態に合わせる
- `.ai/gaps.md` の G-044: 仕分けを「決定」にし、理由に `残りはない` と、どこで確かめたか（このチケット）を書く。出どころに YOH-107 を足す
- `.ai/deploy/readiness.md` の「ジョブの Flutter SDK」の行: 出どころに YOH-107 を足す（`check_readiness.sh` が通る形で）
- ジョブの道具が `sh scripts/prepare.sh` 自体を断るとき: ジョブは止めない（ADR 0010）。`app/.flutter-version` と文書の直しのうち
  `prepare.sh` に頼らない部分を進め、断られた命令を変更の説明に書く。秘書がワークツリーで `prepare.sh` を動かし、
  `flutter --version` の確かめは `sh scripts/check.sh` を通して行う。確かめられなければ done にしない
- 動かないとき（`.flutter-sdk/` の SDK が権限などで動かない）: このチケットは done にしない。分かった原因を G-044 の理由に書く。
  マスターに聞く論点は、ジョブで `sh scripts/prepare.sh` を許すか（SDK を取るネットワークと `bin/cache/` への書き込みを含む）で、
  `.ai/open-questions.md` の OQ-006（要回答。`- 止める M: M1`）にすでにある。新しく立てず、答えを待つ
- 変えないもの: `scripts/prepare.sh` の作り（YOH-106 の範囲）・`app/` の中身（`.flutter-version` のほか）・CI の Flutter SDK（別の gaps の行）・`.ai/roadmap.md`・`.ai/mvp.md`

## 受け入れ確認
- `.ai/environment.md` §2 に、ジョブの中で `.flutter-sdk/` の SDK の `flutter --version` が動いたことが、確かめた日と版とともに書かれている
- `.ai/environment.md` の「マスターが用意するもの」の表の Flutter SDK（ジョブ）の行の主版が、確かめた版と合っている
- `.ai/gaps.md` の G-044 の行が「決定」で、理由に `残りはない` がある
- `app/.flutter-version` があり、版が `.flutter-sdk/VERSION` と表の主版に合う
- `sh scripts/check.sh` が通る
