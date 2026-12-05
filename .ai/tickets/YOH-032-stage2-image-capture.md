# YOH-032 G-020 段 2 画像取り込みを作る
状態: open
M: M1
種類: 実装

## 目的

YOH-025 の子。`roadmap.md` の M1 の「実装の段」の段 2（FR-025〜FR-030・FR-037・FR-038）を作る。OCR は
`environment.md` の §1 の「OCR の呼び方」の仮の既定（`gaps.md` の G-020）で形にし、作ってから見直す。

## 依存

- 段 1（YOH-031）の受け入れ条件を満たしていること
- YOH-027（段 1・段 2 の TC）が done であること
- 設計文書: `security.md`（カメラと写真の権限・画像の保存・経路ごとの断る条件）・`environment.md`（§1 の OCR の呼び方・
  §2 の OCR の計測の置き場所）・`api.md`（差し替え口 `TextRecognizer`）・ADR 0001・ADR 0004・ADR 0005

## 範囲

- 撮影・写真からの選択（複数枚）・スクリーンショットの取り込み（FR-025）、合計金額・日付・店名の読み取り（FR-026〜FR-028）、
  確認カード（FR-029・FR-030・FR-038）、画像の保存と削除（FR-037）
- G-020: 公式の ONNX Runtime Mobile の C API を `dart:ffi` で直に呼び、PP-OCR の検出・認識の前処理と後処理を Dart で書いて
  端末なしで単体テストする。呼び方は差し替え口 `TextRecognizer` の内側に閉じる。作ったあと、仮の既定と違った点を
  `environment.md` の §1 と `gaps.md` の G-020 に書き、G-020 を「決定」にするか暫定のまま見直す点を書く
- 取り込みの経路の守り（`security.md` の「経路ごとの断る条件と流量の上限」: JPEG・PNG・HEIC だけ・長辺 4,000px に縮める・
  1 回 30 枚まで・金額と字数の上限）を「取り込みの確かめ」と「入力の確かめ」で守る
- 既存の TC-001〜TC-006 は OCR の部品の TC で、受け持ちは YOH-018・YOH-019 のまま変えない

## 受け持つ TC

TC-021・TC-022・TC-023・TC-024・TC-025・TC-026・TC-027・TC-028

## 受け入れ確認

- 受け持つ TC の「自動」のテストが `app/test/` にあり、`sh scripts/check.sh` から動いて通る
- 取り込みの経路の守り（形式・長辺・枚数・金額と字数の上限）を TC-025・TC-027 のテストで確かめる
- OCR の前処理と後処理の単体テストが端末なしで `sh scripts/check.sh` から動く
- `environment.md` の §1 と `gaps.md` の G-020 が、作った呼び方の今の状態になっている
- TC-021・TC-028（手）の結果が `report.md` の「動作確認」に iOS と Android の両方ある
- `sh scripts/check.sh` が通る
