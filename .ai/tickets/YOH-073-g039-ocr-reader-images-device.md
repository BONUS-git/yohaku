# YOH-073 G-039 OCR の読み取りの確かめと画像と実機の計測を作る
状態: open
M: M1
種類: 実装

## 目的

`.ai/gaps.md` の G-039 を作る。YOH-018 が作った道具・一覧・集計（TC-002・TC-003・TC-090）の上に、読み取りの確かめ（TC-001）・
描いた画像・実機の計測（TC-004・TC-005）を足し、`report.md` の「動作確認」に記録する（NFR-014・NFR-015。G-002）。
TC-001・TC-004・TC-005 を受け持つ。

## 依存

- 前に要るもの: `roadmap.md` の「段の受け入れ条件の計測を作るチケット」の表の、YOH-073 の行の「前に要るもの」が done
- `app/`（Flutter のプロジェクト。`TextRecognizer` とレシートの読み取り。`architecture.md`）
- `environment.md`（両 OS の開発・検証環境と、`scripts/check.sh` から `flutter test` を動かす準備）

## 範囲

- `app/test/ocr/` に、完全に読めたときの文字の行（`app/tool/ocr_samples/lines.py` の `build_lines` が作る行）から、
  レシートの読み取りが合計金額・日付・店名を正解どおりに取ることを確かめる `flutter test`（TC-001）を、
  `scripts/check.sh` から動かす
- `app/test_resources/ocr/` に、`app/tool/ocr_samples/render.py` で描いた 60 枚の画像・`lines.json`・フォントのライセンスの表示を
  置き、`font.sha256` を固定する（TC-003 の画像の点検が動く）
- 層 B の integration_test（TC-004・TC-005）と、`report.md` の「動作確認」の「OCR の精度」の小節。
  集計は `app/tool/ocr_samples/metrics.py`（YOH-018）で出す
- 変えない: YOH-018 の道具・一覧・集計の仕様（変えるなら TC-002・TC-003・TC-090 も同じ変更で直す）

## 受け入れ確認

- TC-001 が `sh scripts/check.sh` から動き、通る
- 60 枚の画像・`lines.json`・フォントのライセンスの表示が `app/test_resources/ocr/` にあり、TC-003 の画像の点検が通る。
  画像に、実在の店・人・団体の名と個人の情報がない
- TC-004・TC-005 の結果が、`tests/test-plan.md` の「記録の形」で `report.md` の「動作確認」に iOS と Android の両方ある
- `.ai/gaps.md` の G-039 が「決定」で、理由に「残りはない」がある
- `sh scripts/check.sh` が通る
