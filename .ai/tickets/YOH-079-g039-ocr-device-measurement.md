# YOH-079 G-039 OCR の精度を両 OS の実機で測る
状態: open
M: M1
種類: 実装
担当: ジョブ

## 目的

`.ai/gaps.md` の G-039 の (c)。YOH-018 が作った集計（`app/tool/ocr_samples/metrics.py`・TC-002）の上に、層 B の
integration_test と両 OS の実機の計測（TC-004・TC-005）を足し、`report.md` の「動作確認」の「OCR の精度」の小節に記録する
（NFR-014・NFR-015）。YOH-073 の子。TC-004・TC-005 を受け持つ。

## 依存

- 前に要るもの: `roadmap.md` の「段の受け入れ条件の計測を作るチケット」の表の、YOH-079 の行の「前に要るもの」が done
- `roadmap.md` の M1 の「着手の前に済ませるチケット」の表の下の (e)（着手の前に範囲の画面と機能を数え、2 つ以上なら先に子に分ける）
- `app/`・レシートの読み取り（FR-026）・`TextRecognizer`
- `environment.md`（両 OS の実機）

## 範囲

- ジョブが作るもの: `app/integration_test/ocr_accuracy_test.dart`（画像 → `TextRecognizer` → レシートの読み取り → 正解と比べる。
  結果を画面とログに JSONL で出す）、動かす手順、`report.md` の「動作確認」の「OCR の精度」の小節の枠。集計は `metrics.py`
- マスターが確かめるもの: iOS と Android の実機を機内モードにして `flutter test integration_test/ocr_accuracy_test.dart` を動かし、
  `metrics.py` の出力の行を `report.md` に写す
- 精度の値に合否を置かない。合否は「全サンプルで最後まで終わり、記録がそろうこと」（`tests/test-plan.md`）
- 変えない: YOH-018 の道具・一覧・集計の仕様（変えるなら TC-002・TC-003・TC-090 も同じ変更で直す）

## 受け入れ確認

- ジョブが作るもの: `app/integration_test/ocr_accuracy_test.dart` があり、結果を JSONL で出し、`metrics.py` で「記録の形」の行にできる。
  動かす手順と、`report.md` の「動作確認」の「OCR の精度」の小節の枠がある
- マスターが確かめるもの: TC-004・TC-005 の結果が、`tests/test-plan.md` の「記録の形」で `report.md` の「動作確認」に
  iOS と Android の両方ある（両 OS の実機で測る）
- `sh scripts/check.sh` が通る
