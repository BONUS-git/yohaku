# YOH-111 R-060 YOH-107 と YOH-080 の前後が一方の向きでない
状態: done
M: M2
種類: 指摘の対応
担当: ジョブ

## 目的
YOH-107 と YOH-080 の前後が決まっていない。
- YOH-107 は `app/.flutter-version` を前に要るとするが、それを作るのは YOH-080 の範囲である
- YOH-107 の範囲は「YOH-080 の done は待たず」と書いている
- 一方で YOH-080 は、YOH-107 が確かめる `.flutter-sdk/` の SDK が動くことを前提にしている

どちらから出しても止まりうるので、前後を一方の向きだけにする。

## 依存
- 前に要るもの: なし

## 範囲 `[assumed]`
- `.flutter-version` を置く作業を YOH-080 から YOH-107 に移す（YOH-106 は done なので、移し先は YOH-107）
- YOH-107 の前に要るものを「YOH-106 が done」と「OQ-006 の答えが出て、ジョブで `sh scripts/prepare.sh` が動く」にする（YOH-107 もジョブの中で `prepare.sh` を動かすので、YOH-080 と同じ形で失敗しないように。チケットと roadmap の表の行 18 の両方）
- YOH-107 の範囲の「変えないもの」から `app/.flutter-version` を除く（`app/` の中身のうち、置くのは `.flutter-version` だけとする）。「分け方」の「YOH-080 の done は待たず」の文を、新しい前後（YOH-107 が先、YOH-080 が後）に合わせる
- roadmap の表の下の決まり (c)「表のどの行も前に要るものは『なし』」の文を、行 18 の前に要るもの（YOH-106 の done・OQ-006）に合わせて直す。輪にならないことは残す
- `.ai/roadmap.md` の「着手の前に済ませるチケット」の表に、YOH-107 を行 18 として足す。YOH-080 は「その表がすべて done」の条件で YOH-107 を待ち、前後が一方の向きになる
- 決まり (i) の「`.flutter-version` はなければ今のまま」の文を、この前後に合わせる
- G-044・`.ai/environment.md` §2・`.ai/retros.md` に `.flutter-version` を置くチケットを書いた箇所があれば、YOH-107 に合わせる

## 受け入れ確認
- YOH-080 の範囲に `.flutter-version` がなく、YOH-107 の範囲にある
- YOH-107 の前に要るものに、YOH-080 も `app/.flutter-version` もない。YOH-106 の done と OQ-006 がある（チケットと roadmap の行 18 の両方）
- roadmap の表に YOH-107 の行がある
- roadmap の表の下の決まり (c) と行 18 が食い違わない
- YOH-107 の範囲に、`app/.flutter-version` や YOH-080 の done を待たないことを禁じる文が残っていない
- YOH-080 と YOH-107 のあいだに依存の輪がない
- `sh scripts/check.sh` が通る
