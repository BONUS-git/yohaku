# YOH-128 M2 の FR のうちアプリを使わない TC（TC-113・TC-114）を作る
状態: done
M: M2
種類: 実装
担当: ジョブ
親: なし

## 目的

- M2 の FR（FR-039〜FR-043）の TC（TC-109〜TC-115）のうち、アプリのコードを使わない TC-113（FR-042）と TC-114（FR-043）を受け持つ。受け持つ TC の番号は `roadmap.md` の「段の実装のチケットと受け持つ TC」の表にある。
- TC-109・TC-111・TC-112・TC-115 は G-061 で YOH-155 の子の YOH-160（TC-109）・YOH-161（TC-111・TC-115）・YOH-162（TC-112）が受け持つ（手の TC-110 は YOH-154）。
- REQ-150（方式の設計待ち。G-054・YOH-142）は含めない。

## 依存

- 前に要るもの: `roadmap.md` の M1 の表のチケットがすべて done（M1 の受け入れ条件を満たしている）。YOH-127 が done

## 範囲

- TC-113（FR-042）: 段階の点検。`scripts/test_check_roadmap.sh` に TC-113 のケースを足し、結果を `test-results/roadmap.xml` に出す
- TC-114（FR-043）: レポジトリの外のサンプルでの OCR の計測。`app/tool/ocr_samples/external.py` とそのテスト。security.md・environment.md の守り（レポジトリの中のパスを断る・結果を端末の外に送らない）をテストで確かめる
- 変えないもの: `.ai/mvp.md`・`.ai/status.md`・`standards/`

## 受け入れ確認

- TC-113 と TC-114 が `sh scripts/check.sh` から動き、通る
- `security.md` と `environment.md` の外のサンプルの道具の守りを、TC-114 のテストで確かめている（レポジトリの中のパスを読まずに 1・一覧の形の誤り・画像がない・id の重なりで 1・結果は標準出力にだけ）
- TC-109・TC-111・TC-112・TC-115 は G-061（YOH-155 の子の YOH-160（TC-109）・YOH-161（TC-111・TC-115）・YOH-162（TC-112）が受け持つ）
- `sh scripts/check.sh` が通る
