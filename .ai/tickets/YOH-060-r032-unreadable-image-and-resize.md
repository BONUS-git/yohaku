# YOH-060 R-032 読めない画像を保存させるかが security.md と api.md で違う
状態: done
M: M1
種類: 指摘の対応

## 目的

`.ai/reviews/0009-m1-design-docs-review.md` の R-032・R-046 を直す。「読めない画像」の空のカードを保存できるかが文書で違い、
長辺 4,000px に縮める処理を受け持つ所がない。カメラの権限を断られたときの結果の形も `api.md` にない。

## 依存

- 前に要るもの: なし

## 範囲

- 読めない画像のカードの保存の可否を 1 つに決める（技術と設計の細部。決めた理由を書き `[assumed]` とする）
- `.ai/security.md`・`.ai/api.md`・`.ai/diagrams/capture-sequence.md`・`.ai/tests/test-plan.md`（該当の TC）をそろえる
- 縮める処理を受け持つ層か差し替え口（`ImageStore` か `TextRecognizer`）を `api.md` に書く
- `ImagePicker.takePhoto` が権限を断られたときの結果の形を `api.md` に書く
- 変えない: `.ai/mvp.md`・`.ai/roadmap.md`・`.ai/design/`・`.ai/status.md`

## 受け入れ確認

- 読めない画像のカードの保存の可否が `security.md`・`api.md`・図・`test-plan.md` で同じ
- 4,000px に縮める処理を受け持つ所が `api.md` に 1 つある
- カメラの権限を断られたときの結果の形が `api.md` にある
- `sh scripts/check.sh` が通る
