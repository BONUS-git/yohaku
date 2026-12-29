# YOH-162 TC-112 アプリ名の定数を作る
状態: open
M: M2
種類: 実装
担当: ジョブ
親: YOH-155

## 目的

- FR-041・REQ-146 の確かめ（TC-112）を作る。YOH-155 の子。

## 依存

- 前に要るもの: `roadmap.md` の M1 の表のチケットがすべて done（M1 の受け入れ条件を満たしている）。YOH-160 が done（`scripts/checks/` のファイルを動かす行が `scripts/check.sh` にある）
- アプリ名は OQ-010 で「余白」に決まった（FR-041・G-003）

## 範囲

- 定数を `app/lib/domain/app_name.dart` に置く（`appDisplayName = '余白'`・`appFileStem = 'yohaku'`。`api.md` の記述に従う）。そこから `csvFileName` を作る
- `'余白'` は OQ-010 で決まった名前。ファイル名の頭 `'yohaku'` はその読みから置いた `[assumed]`
- 名前の検索の点検を `scripts/checks/` に 1 ファイルで足す（`scripts/check.sh` の行は YOH-160 が足す）。崩した偽物は一時領域に作り、1 で終わるテストを書く
- 単体テストは `app/test/domain/app_name_test.dart` `[assumed]`
- 変えないもの: `.ai/mvp.md`・`.ai/status.md`・`standards/`

## 受け入れ確認

- TC-112 が `sh scripts/check.sh` から動き、通る
- `sh scripts/check.sh` が通る
