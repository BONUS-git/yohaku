# YOH-016 G-002 OCR の精度の計測を作る
状態: open
M: M1
種類: 実装

## 目的

`tests/test-plan.md` の「OCR の精度の計測」の節（ADR 0005）のとおり、OCR の精度を計測する道具と画像を作り、
両 OS の実機で計測して `report.md` の「動作確認」に記録する（NFR-014・NFR-015。`gaps.md` の G-002）。
TC-001〜TC-005 を受け持つ。

## 依存

- `app/`（Flutter のプロジェクト。`TextRecognizer` とレシートの読み取り。`architecture.md`）
- `environment.md`（両 OS の開発・検証環境と、`scripts/check.sh` から `flutter test` を動かす準備）

## 範囲

- `app/tool/ocr_samples/` に、`samples.json` から画像を描く道具（Noto Sans JP・固定の種の劣化）
- `app/test_resources/ocr/` に、描いた 60 枚の画像とフォントのライセンスの表示
- 正解と比べるそろえ方と集計（項目ごとの一致・空・誤り、店名の文字誤り率、3 項目とも一致、OCR と読み取りの区間の時間）。NFR-009 の撮影から確認カードまでの時間は範囲の外（写真の記録の FR の TC で測る）
- 層 A のテスト（TC-001〜TC-003）を `scripts/check.sh` から動かす
- 層 B の integration_test（TC-004・TC-005）と、`report.md` の「動作確認」の「OCR の精度」の小節

## 受け入れ確認

- TC-001〜TC-003 が `sh scripts/check.sh` から動き、通る
- TC-004・TC-005 の結果が、`tests/test-plan.md` の「記録の形」で `report.md` の「動作確認」に iOS と Android の両方ある
- 画像と `samples.json` に、実在の店・人・団体の名と個人の情報（人名・電話・住所・会員番号・カード番号）がない
- `sh scripts/check.sh` が通る
