# YOH-034 G-020 段 2 画像取り込みを実装する
状態: open
M: M1
種類: 実装
担当: ジョブ

## 目的

`.ai/roadmap.md` の M1 の段 2（FR-025〜FR-030・FR-037・FR-038）を実装する。`.ai/gaps.md` の G-020 の仮の既定
（`environment.md` の §1 の「OCR の呼び方」: ONNX Runtime Mobile の C API を `dart:ffi` で呼び、前処理と後処理は Dart）を
形にし、作ってから見直す。YOH-025 の子。

## 依存

- 前に要るもの: YOH-183 が done。YOH-093・YOH-029・YOH-033 が done か受け入れ確認を満たしている（YOH-029 は段 2 の TC で done。YOH-033 は段 1 `[assumed]`）
- `roadmap.md` の M1 の「着手の前に済ませるチケット」の表の下の (e)（着手の前に範囲の画面と機能を数え、2 つ以上なら先に子に分ける）
- 設計文書: `security.md`（カメラと写真の権限・画像の保存）・`environment.md`（§1・§2）・`api.md`・`async.md` の ③ ④・ADR 0001・ADR 0004
- `.ai/roadmap.md` の M1 の「着手の前に済ませるチケット」の表の下の (a)（画面を作る前に `design/notes.md` とモック `design/mock/a-paper-gray/` を読む）
- モック `design/mock/a-paper-gray/capture.html`（確認カード。月表示の右下の「撮って記録」から開く。`.ai/features.md` の「画面との対応」）
- `design/notes.md` の「守ること」（金額のない確認カードは「保存」を押せない形にし、その場で理由を出す）

## 受け持つ TC

TC-032・TC-033・TC-034・TC-035・TC-036・TC-037・TC-038・TC-039・TC-040・TC-041・TC-096（`.ai/tests/test-plan.md`）

## 範囲

- 月表示（YOH-082）の右下の入口「撮って記録」（G-074）
- 既存の TC-001〜TC-006 は OCR の部品の TC で、受け持ちは `tests/test-plan.md` の「部品の受け入れ確認」の表のとおり（YOH-018・YOH-088・YOH-151・YOH-019・YOH-152。YOH-073 は YOH-077・YOH-088・YOH-114・YOH-124・YOH-079・YOH-151 の親）
- 撮る・写真から複数枚を選ぶ・スクリーンショットを選ぶ取り込み、`TextRecognizer` の ONNX Runtime の実装、読み取りの
  ドメインの関数、確認カード、まとめての取り込み、画像の保存と掃除と自動削除
- OCR のモデルのファイルを `app/assets/ocr/` に置き、行を `models.sha256` に足す `[assumed]`（行のない `models.sha256` と、それを
  照らす点検は YOH-080 が作る。G-025）。モデルの取得にネットワークが要るなど、ジョブの中で置けないときは、変更の説明に書いて
  このチケットを open のままにする
- 呼び方を作ってみて仮の既定と変わったら、`environment.md` の §1 と `gaps.md` の G-020 を同じ変更で今の状態に直す

## 受け入れ確認

- 受け持つ TC のすべてが `sh scripts/check.sh` から自動で動いて通る
- 取り込みの経路の守り（`security.md` の「経路ごとの断る条件と流量の上限」: JPEG・PNG・HEIC だけ・30 枚まで・長辺 4,000px に縮める・
  金額と字数の上限）が TC-033・TC-041 で確かめられている
- `security.md` の「写真の保持と消去」の、選ぶ部品のキャッシュの写しを消す守りが TC-096 で確かめられている
- `report.md` の「動作確認」に、流れの 4 を iOS と Android の両方でネットワークなしで通した記録と、NFR-009 と OCR の精度の計測の結果がある
- TC-042（G-024 の (a)）の点検が、部品（カメラ・写真の選択・OCR）のマニフェストを含む本物のマージ済みのリリース版のマニフェストを確かめる
  形に替わっている（`src/main` に `src/release` を重ねる近似のままにしない）。替えられないなら、足した部品ごとの権限
  （`INTERNET` など）の有無を点検に足す。部品を足したあとも権限が `READ_CALENDAR` と、androidx が足す自分のアプリの署名の権限
  （`<applicationId>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`。外への通信をしない）だけであること（NFR-004・NFR-005）を崩した入力で確かめる
- `sh scripts/check.sh` が通る
