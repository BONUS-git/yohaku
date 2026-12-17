# YOH-109 2026-12-17 に失敗した変更の振り返りを retros.md に書く
状態: done
M: M1
種類: 振り返り
担当: ジョブ

## 目的
目標の履歴で failed になった 2026-12-17 の変更 3 件（YOH-078 の 1 回、YOH-080 の 1 回目・2 回目）を `.ai/retros.md` に記録する。

## 依存
- 前に要るもの: なし

## 範囲
- `.ai/retros.md`: YOH-078 の節を足す。YOH-080 の節はすでにあるので新しい節は足さず、目標の履歴の回の番号
  （1 回目: 版の違い、2 回目: `sh scripts/prepare.sh` が権限で断られた）に合わせて書き直す。各回に
  「問題」「根本原因」「気づけなかった理由」「再発防止」を置く。YOH-080 の 2 回目の再発防止は、
  チケット側で直すこととマスターの判断を待つことに分ける
- `.ai/tickets/YOH-106-yoh080-prepare-flutter-sdk.md`・`.ai/environment.md` §2: 回の番号と 2 回目の失敗の書き方を retros.md に合わせる
- `.ai/open-questions.md`: ジョブで `sh scripts/prepare.sh` を許すかの要回答 OQ-006 を立てる（`- 止める M: M1`）。
  変更が作られなくてもマスターに届く経路にする
- `.ai/gaps.md` の G-044: 理由に、2 回目の失敗と OQ-006 を書き足す
- `.ai/tickets/YOH-107-g044-confirm-flutter-sdk-in-job.md`: 「動かないとき」に、`prepare.sh` 自体を断られる場合と OQ-006 を指す書き方を足す
- `.ai/INDEX.md`: このチケットの行を足す（ほかの行は変えない）
- 変えない: コード・`scripts/`・`.ai/status.md`・YOH-078・YOH-080

## 受け入れ確認
- `.ai/retros.md` に YOH-078 の 1 回と YOH-080 の 1 回目・2 回目がそれぞれ書かれ、問題・根本原因・気づけなかった理由・再発防止の 4 項目がそろっている
- YOH-080 の 2 回目の再発防止が、チケット側で直すことと、マスターの判断を待つことに分かれている
- `.ai/retros.md` に `/Users/` や `/home/` で始まるパスがない
- `.ai/INDEX.md` に `.ai/tickets/YOH-109-retros-failed-changes-1217.md` の行がある
- `sh scripts/check.sh` が通る
