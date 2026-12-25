# YOH-018 OCR の精度の計測を作る
状態: done
M: M1
種類: 実装

## 目的

`tests/test-plan.md` の「OCR の精度の計測」の節（ADR 0005）のとおり、OCR の精度を計測する道具・サンプルの一覧・集計を作る
（NFR-014・NFR-015。`gaps.md` の G-002）。TC-002・TC-003・TC-090 を受け持つ。画像・読み取りの確かめ・実機の計測は
G-039（親は YOH-073）。

## 依存

- なし（標準ライブラリだけの Python 3.9 以上。`environment.md`）

## 範囲

- `app/tool/ocr_samples/` に、`samples.json`（サンプルの一覧）と、一覧から画像に描く行を作る道具（`lines.py`・`render.py`）
- 正解と比べるそろえ方と集計（`normalize.py`・`metrics.py`。項目ごとの一致・空・誤り、店名の文字誤り率、3 項目とも一致、
  OCR と読み取りの区間の時間）。結果にない id は誤りに数え、記録の形の 11 列を出す。
  NFR-009 の撮影から確認カードまでの時間は範囲の外（TC-006。G-040。計測のビルドは YOH-074、実機の計測は YOH-152）
- 層 A のうち端末なしで動くもの（TC-002・TC-003）と、テストの走らせ方（TC-090）を `scripts/check.sh` から動かし、
  結果を JUnit XML（`test-results/`）に書く。skip にしない
- 範囲の外（G-039。親は YOH-073）: TC-001、`app/test_resources/ocr/` の 60 枚の画像とフォントのライセンスの表示、
  TC-004・TC-005 と `report.md` の「OCR の精度」の小節

## 受け入れ確認

- TC-002・TC-003・TC-090 が `sh scripts/check.sh` から動き、通る。JUnit XML（`test-results/ocr-samples.xml`）に skip がない
- `metrics.py` が結果にない id を誤りに数え、一覧にない id を数えない。コマンドは記録の形の 11 列をすべて埋める
- `samples.json` と描く行に、実在の店・人・団体の名と個人の情報（人名・電話・住所・会員番号・カード番号）がない
  （画像は G-039）
- TC-001・60 枚の画像・TC-004・TC-005 は G-039（`gaps.md`）に向かう M を付けて書いてある
- `sh scripts/check.sh` が通る
