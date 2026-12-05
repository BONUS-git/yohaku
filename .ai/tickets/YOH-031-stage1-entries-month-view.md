# YOH-031 G-025 段 1 エントリ・月表示・手入力を作る
状態: open
M: M1
種類: 実装

## 目的

YOH-025 の子。`roadmap.md` の M1 の「実装の段」の段 1（FR-001〜FR-008・FR-031〜FR-034）を作る。`app/` を作り、
`environment.md` の §1・§2・§5 の準備と点検（`gaps.md` の G-025 の (a)〜(c)）を形にする。G-012 の境目のうち、
FR-005・FR-034 の今日と明日の境目と、月のサマリーの実績と予定の合計の実装を受け持つ。

## 依存

- YOH-027（段 1・段 2 の TC）が done であること。done になるまで実装に入らない
- 設計文書: `architecture.md`・`db.md`・`api.md`・`security.md`・`environment.md`・ADR 0001・ADR 0004

## 範囲

- `app/` を作り、エントリ（FR-001〜FR-008）・手入力（FR-031）・月表示（FR-032）・日の詳細（FR-033）・月のサマリー（FR-034）を作る。
  FR-032・FR-033 の予定の表示の部分は段 3（YOH-034）、定期項目の回の部分は段 4（YOH-035）。FR-006 の定期項目の回の部分は段 4
- G-025 の (a) `scripts/prepare.sh` を足す（`.flutter-version` の Flutter SDK を確かめ、`flutter pub get` で依存を取り、
  コミットした OCR のモデルを `app/assets/ocr/models.sha256` と照らす。モデルは取らない）
- G-025 の (b) `.gitignore` に `key.properties`・keystore・ローカルの xcconfig・`.dart_tool/`・ビルドの出力を足す
- G-025 の (c) `scripts/check.sh` に足す: `app/` で `flutter test --no-pub` を動かす（Flutter SDK がなければ黙って飛ばさず失敗する）、
  コミットしたモデルの SHA-256 を照らす（ファイルがないか値が合わなければ失敗する）、署名の鍵と `key.properties` が
  レポジトリに入っていないことを確かめる
- G-025 の (d)（秘書の CI に Flutter SDK を用意し `prepare.sh` を動かす）は秘書の CI の側の作業で、このチケットは `.github/` を変えない
- 手入力の経路の守り（`security.md` の「経路ごとの断る条件と流量の上限」の金額の範囲と字数の上限）を「入力の確かめ」で守る

## 受け持つ TC

TC-007・TC-008・TC-009・TC-010・TC-011・TC-012・TC-013・TC-014・TC-015・TC-016・TC-017・TC-018・TC-019・TC-020

## 受け入れ確認

- 受け持つ TC の「自動」のテストが `app/test/` にあり、`sh scripts/check.sh` から動いて通る
- G-012 の境目の TC-012（今日の日付のエントリは実績）・TC-013（明日の日付のエントリは予定）・TC-018（月のサマリーの実績と予定の合計）が通る
- 手入力の経路の守り（金額は 1〜9,999,999,999 円・利用先は 100 字まで・メモは 1,000 字まで。`security.md` の
  「経路ごとの断る条件と流量の上限」）を TC-008・TC-016 のテストで確かめる
- `scripts/prepare.sh` があり、G-025 の (a) を行う
- `.gitignore` に G-025 の (b) のものがある
- `scripts/check.sh` が G-025 の (c) の 3 つを行い、Flutter SDK がないときに失敗する
- TC-020（手）の結果が `report.md` の「動作確認」に iOS と Android の両方ある
- `sh scripts/check.sh` が通る
