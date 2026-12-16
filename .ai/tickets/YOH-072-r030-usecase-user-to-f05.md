# YOH-072 G-038 ユースケース図で F-05 に利用者からの線がない
状態: done
M: M1
種類: 指摘の対応

## 目的
`.ai/gaps.md` の G-038（レビュー 0008 の R-030）を直す。`features.md` の「画面との対応」では、設定の画面で利用者が F-05
（FR-037 の「OCR 後に画像を自動削除する」）を直接選ぶが、`.ai/diagrams/usecase.md` では F-05 に F-04 からの「使う」の線しかない。

## 依存
- 前に要るもの: なし（`roadmap.md` の「着手の前に済ませるチケット」の表にも、ほかのチケットの前に要るものにも入れない。暫定の行）

## 範囲
- `.ai/diagrams/usecase.md` の mermaid ブロックに `user --> f05` を足す（`user --> f04` の次）
- 図の冒頭の `- FR:`・`- ADR:` の行と食い違わないことを確かめる（FR-037 は既に `- FR:` にある）
- `.ai/gaps.md` の G-038 を「決定」にし、理由に決めた先と「残りはない」を書く
- 変えない: `.ai/mvp.md`・`.ai/roadmap.md`・`.ai/design/`・`.ai/status.md`・ADR・`.ai/reviews/`

## 受け入れ確認
- `.ai/diagrams/usecase.md` の mermaid ブロックに `user --> f05` の行がある
- `.ai/gaps.md` の G-038 が「決定」で、理由に「残りはない」がある
- `sh scripts/check.sh` が通る
