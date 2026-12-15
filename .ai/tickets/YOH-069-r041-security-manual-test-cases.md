# YOH-069 R-041 security.md が「手」で確かめるとした守りに TC がない
状態: open
M: M1
種類: 指摘の対応

## 目的

`.ai/reviews/0009-m1-design-docs-review.md` の R-041 を直す。`.ai/security.md` の脅威と守りの表が「手」で確かめるとした守り
（他のアプリから読まれる・端末をなくす・ログやクラッシュ報告から漏れる）に、`.ai/tests/test-plan.md` の TC がない。

## 依存

- 前に要るもの: なし

## 範囲

- `.ai/tests/test-plan.md` に、3 つの守りの TC（手順・OS・結果の置き場所）を足す
- TC の行を足す同じ変更で受け持つチケットを決め、`.ai/roadmap.md` §4 の表のそのチケットの行に TC の番号を書く
- 変えない: `.ai/mvp.md`・`.ai/status.md`

## 受け入れ確認

- 3 つの守りのそれぞれに TC があり、「手」の理由が書いてある
- 各 TC の受け持つチケットが書いてあり、`roadmap.md` §4 の表の行にその番号がある
- `sh scripts/check.sh` が通る
