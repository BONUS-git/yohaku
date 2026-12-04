# YOH-022 開発・検証環境の構築計画を書く
状態: done
M: M1
種類: 設計の文書

## 目的

この段階の目標の条件 10（`.ai/environment.md` に開発・検証環境の構築計画）を進める。`.ai/environment.md` を書き、
`triage.md` の K-005 を解く。K-005 が求める G-020（ONNX Runtime の呼び方と PP-OCR の前処理・後処理）を
`environment.md` の §1 で `[assumed]` で決め、`gaps.md` の G-020 を「決定」にする。`open-questions.md` の RK-007
（SDK の準備と動かし方）の扱いが指す先を作る。

## 範囲

- `.ai/environment.md` を新しく書く。節は「## §1 開発環境のスタック」「## §2 検証環境」「## §3 IaC の設計」
  「## §4 しないこと」「## §5 秘密の値と設定」
- 食い違う文書を同じ変更で直す: `architecture.md`（文字の認識の技術・版の固定・置き場所）・`security.md`（脅威の表）・
  `tests/test-plan.md`（準備と動かし方の参照）・`roadmap.md`（段 1・段 2 の依存）・`gaps.md`（G-020・G-025・G-026）・
  `open-questions.md`（RK-001・RK-007 の扱い）・`INDEX.md`
- `scripts/check_environment.sh` とそのテストを足し、`scripts/check.sh` から動かす
- 変えないもの: `brief.md`・`mvp.md`・`status.md`・`triage.md`・`requirements.md`・`.gitignore`。ADR は足さない
  （ADR 0004 を置き換えず、G-020 は `[assumed]` で決める）
- `app/` がまだないので、準備の台本・`.gitignore`・`check.sh` の `flutter test` と秘密の値の点検は段 1 に向けて
  `gaps.md` の G-025 に置く。M3 で要りうる IaC は G-026 に置く
- 新しい「要回答」は足さない（決めることはすべて技術の判断で、M1 を止めるものがない）

## 受け入れ確認

- `.ai/environment.md` に「## §1 開発環境のスタック」「## §2 検証環境」「## §3 IaC の設計」「## §4 しないこと」
  「## §5 秘密の値と設定」の見出しがある
- §3 に「M1 では IaC の対象なし」と、その理由（`architecture.md` のとおりサーバー・ホスティングを持たない。NFR-016）が書かれている
- §1 に ADR 0004 の番号が出てくる
- `.ai/INDEX.md` に `` `.ai/environment.md` `` がバッククォートで書かれている
- `gaps.md` の G-020 の仕分けが「決定」で、`environment.md` の §1 を指している
- `gaps.md` に G-025（M1）と G-026（M3）の行がある
- `open-questions.md` の RK-007 の扱いが `environment.md` の §2 を指し、「K-001 のあとに書く」が残っていない
- `open-questions.md` に新しい「要回答」がない
- `sh scripts/check.sh` が通る（`scripts/check_environment.sh` とそのテストを含む）
