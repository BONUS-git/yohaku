# YOH-068 R-040 M1 の受け入れ条件の deploy/readiness.md を作るチケットがない
状態: open
M: M1
種類: 指摘の対応

## 目的

`.ai/reviews/0009-m1-design-docs-review.md` の R-040 を直す。M1 の受け入れ条件が `deploy/readiness.md` を求めるのに、作るチケットがない。

## 依存

- 前に要るもの: なし

## 範囲

- `deploy/readiness.md` に、両 OS で公開できる状態までの手順を書く（`.ai/architecture.md` の「署名・提出・審査の申請だけになっている状態」）。
  デプロイ・ストアへの公開・外部のアカウントの操作はしない（計画として文書に書くだけ）
- `.ai/roadmap.md` の M1 の依存に、このチケットを書く
- 地図 `.ai/INDEX.md` に載せる
- 変えない: `.ai/mvp.md`・`.ai/status.md`

## 受け入れ確認

- `deploy/readiness.md` があり、両 OS で公開できる状態までの手順が書いてある
- `roadmap.md` の M1 の受け入れ条件の項とこのチケットが結ばれている
- `.ai/INDEX.md` に `deploy/readiness.md` がある
- `sh scripts/check.sh` が通る
