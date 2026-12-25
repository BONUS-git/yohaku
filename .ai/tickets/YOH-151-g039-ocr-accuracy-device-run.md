# YOH-151 G-039 OCR の精度と時間を両 OS の実機で測って記録する
状態: open
M: M1
種類: 実装
担当: マスター

## 目的

`.ai/gaps.md` の G-039 の (c) のうち、マスターの実機の作業。YOH-079 が作った integration_test と手順で、両 OS の実機の
OCR の精度と時間を測り、`report.md` の「動作確認」の「OCR の精度」の小節に記録する（NFR-014・NFR-015）。
YOH-073 の子。TC-004・TC-005 を受け持つ。

## 依存

- 前に要るもの: `roadmap.md` の「段の受け入れ条件の計測を作るチケット」の表の、YOH-151 の行の「前に要るもの」が done
- `environment.md`（両 OS の実機）

## 範囲

- マスターがするもの `[assumed]`: iOS と Android の実機を機内モードにして `flutter test integration_test/ocr_accuracy_test.dart` を
  動かし、`app/tool/ocr_samples/metrics.py` の出力の行を `report.md` の「動作確認」の「OCR の精度」の小節に写す
  （手順は YOH-079 が作る）
- 精度の値に合否を置かない。合否は「全サンプルで最後まで終わり、記録がそろうこと」（`tests/test-plan.md`）
- ジョブが作るもの: なし（計測の道具・手順・記録の枠は YOH-079）

## 受け入れ確認

- TC-004・TC-005 の結果が、`tests/test-plan.md` の「記録の形」で `report.md` の「動作確認」に iOS と Android の両方ある
  （両 OS の実機で測る）
