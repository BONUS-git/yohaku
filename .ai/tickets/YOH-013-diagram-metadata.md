# YOH-013 R-006 図のメタデータが固定コードの書き方と違う
状態: done
M: M1
種類: 指摘の対応

## 目的

レビュー 0001 の R-006（E-006）を直す。`.ai/diagrams/roadmap.md` の冒頭を、固定コードが FR と ADR を読み取れる形にする。

## 範囲

- `.ai/diagrams/roadmap.md` の冒頭の行を `- FR: FR-001〜FR-038`・`- ADR: 0001`・`- 確かめた M: M1` の形にする
- 括弧の中などの説明は別の行に移す
- 決めたことが他の文書や ADR と食い違うなら、同じ変更でその文書も直す
- `.ai/status.md` は変えない

## 受け入れ確認

- `.ai/diagrams/roadmap.md` に `- FR: FR-001〜FR-038`・`- ADR: 0001`・`- 確かめた M: M1` の 3 行が文字どおりある
- `.ai/diagrams/roadmap.md` に `- 対応する FR:` と `- 対応する ADR:` の行がない
- `sh scripts/check.sh` が通る
