# YOH-065 R-037 モックの小ボタンが 44px 以上の決まりに当たらない
状態: done
M: M1
種類: 指摘の対応

## 目的

`.ai/reviews/0009-m1-design-docs-review.md` の R-037 を直す。`.ai/design/notes.md` の「押せるものは高さ 44px 以上」に、
モックの `.btn.small`（36px）が当たらない。

## 依存

- 前に要るもの: なし

## 範囲

- `.ai/design/notes.md` の決まりを、小ボタンの押せる領域も含めて言い直す（押せる領域を 44px 以上にする）か、モックの `.btn.small` を直す
- モックを直す場合は確かめ済みの文書の直しなので、次にマスターの確認が要る変更とまとめて出す（CLAUDE.md の決まり）。
  notes.md だけを直す場合は、そのとおりにする
- 変えない: `.ai/mvp.md`・`.ai/status.md`

## 受け入れ確認

- notes.md の決まりと、`style.css` のボタンの高さが食い違わない
- 直したのがモックなら、マスターに確認が要ることを変更の説明に書いた
- `sh scripts/check.sh` が通る
