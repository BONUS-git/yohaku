# YOH-020 機能一覧と優先順位を書く
状態: done
M: M1
種類: 設計の文書

## 目的

`roadmap.md` の M1 の依存（`gaps.md` の G-014 で決定）が指す `features.md` がまだない。機能一覧と優先順位を書き、
`triage.md` の K-003 を解く。この段階の目標の条件 2 を進める。

## 範囲

- `.ai/features.md` を作る。FR-001〜FR-038 を F-NN の機能にまとめ、M1 の中は `roadmap.md` の「実装の段」の順に並べる
- M ごとの FR は `roadmap.md` の「- Mn:」の行から写す。`roadmap.md`・`mvp.md`・`brief.md` は変えない
- `brief-map.md` に F-NN を使っている行はない（見出しの行の `F-01` は書き方の例）ので、そろえる番号はない
- 表の形と FR の受け持ちを確かめる `scripts/check_features.sh` とそのテストを足し、`scripts/check.sh` から動かす
- `.ai/INDEX.md` に `features.md` とこのチケットを載せる

## 受け入れ確認

- `.ai/features.md` に F-NN の表があり、FR-001〜FR-038 のどの番号もいずれかの行に出てくる
- `.ai/features.md` の M1 の機能が受け持つ FR が `.ai/roadmap.md` の `- M1:` の行の FR と同じ
- `.ai/features.md` の M1 の節が roadmap の M1 の段と同じ順で並んでいる
- `.ai/INDEX.md` に `.ai/features.md` の行がある
- `sh scripts/check.sh` が通る
