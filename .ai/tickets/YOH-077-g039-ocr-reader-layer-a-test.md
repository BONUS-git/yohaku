# YOH-077 G-039 OCR の層 A の入力と、その点検を作る
状態: done
M: M1
種類: 実装

## 目的

`.ai/gaps.md` の G-039 の (a) の前半。YOH-018 が作った文字の行（`app/tool/ocr_samples/lines.py` の `build_lines`）から、
層 A（読み取りの規則の確かめ）に渡す入力（60 件の行と正解）を Python の標準ライブラリで作り、その入力の点検（TC-092）を足す。
YOH-073 の子。レシートの読み取り（FR-026）を確かめる TC-001 は、`app/` ができてからの YOH-088 が受け持つ。

## 依存

- 前に要るもの: `roadmap.md` の「段の受け入れ条件の計測を作るチケット」の表の、YOH-077 の行の「前に要るもの」が done
- `roadmap.md` の M1 の「着手の前に済ませるチケット」の表の下の (e)（着手の前に範囲の画面と機能を数え、2 つ以上なら先に子に分ける。この変更は 1 つの機能で、子はない）

## 範囲

- `app/tool/ocr_samples/layer_a.py`（標準ライブラリだけ）: `samples.json` の 60 件それぞれに、`id`・行（`lines.build_lines`）・
  正解（合計金額・日付・店名。ない項目は null）を付けた `app/test_resources/ocr_layer_a/cases.json` を、決まった形で書く。
  `--check` で、ファイルがない・中身が一覧と合わない・個人の情報に見える形がある（`validate.scan_personal_info`）ときに 1 で終わる。
  一覧が `validate.validate` に通らないときは、何も書かずに 1 で終わる
- `app/tool/ocr_samples/tests/test_tc092_layer_a.py`: TC-092。`run_tests.py` が拾い、`scripts/check.sh` から動く
- 置き場 `app/test_resources/ocr_layer_a/` は `[assumed]`。`app/test_resources/ocr/` は YOH-124 の画像の置き場で、
  画像の点検がほかのファイルを断りうるため、別にした
- 変えない: YOH-018 の道具・一覧・集計の仕様（`lines.py`・`normalize.py`・`validate.py`・`samples.json`）、`scripts/check.sh`

## 受け入れ確認

- TC-092 が `sh scripts/check.sh` から動き、通る（skip にしない）
- `cases.json` が `layer_a.py --check` で通る
- `sh scripts/check.sh` が通る
