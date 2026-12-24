# YOH-103 G-048 使う部品のライセンスの表示を作る
状態: open
M: M1
種類: 実装
担当: ジョブ

## 目的

`architecture.md` の「ライセンスの表示」の決めどおり、設定の画面の「ライセンス」の行と、同梱する PP-OCR のモデル（Apache-2.0）・
ONNX Runtime（MIT）のライセンスの文を作る。YOH-102 が決めた中身を作る実装のチケット。

## 依存

- 前に要るもの: `roadmap.md` の「準備書の審査の行を作るチケット」の表の、YOH-103 の行の「前に要るもの」が done・OQ-008 の答えが出ている（`open-questions.md`。ジョブの環境で Flutter SDK が動く）
- `roadmap.md` の「着手の前に済ませるチケット」の表の下の (a)（`design/notes.md` を読む）。「ライセンス」の行はモックにないので、
  `notes.md` の決まりに沿って実装の中で描く（`features.md` の画面の表の下の注）
- 設計文書: `architecture.md` の「ライセンスの表示」・`security.md` の「部品を足すときの確かめ方」

## 受け持つ TC

TC-101（`.ai/tests/test-plan.md`）

## 範囲

- 設定の画面のいちばん下に「ライセンス」の行を置き、押すと `showLicensePage` を開く
- `app/assets/licenses/` に PP-OCR のモデル（Apache-2.0）と ONNX Runtime（MIT）のライセンスの文を置き、`LicenseRegistry.addLicense` で足す
- 範囲の外: ほかの設定の行・モックの変更・フォントの表示（フォントは同梱しない）

## 受け入れ確認

- TC-101 が `sh scripts/check.sh` から自動で動いて通る
- ライセンスの文のファイルは `pubspec.yaml` の assets に入り、実行時に通信して取らない（NFR-004・NFR-007）
- `sh scripts/check.sh` が通る
