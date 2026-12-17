# YOH-100 G-047 準備書に「確かめた M」の行を足す
状態: open
M: M1
種類: 指摘の対応

## 目的

R-058（軽微。`.ai/reviews/0011-phase-evaluation-2026-12-17.md`）への対応。`.ai/deploy/readiness.md` の冒頭に
`- 確かめた M: <M>` の行がなく、M の終わりの見直しで今の M に変えるための行が初めからない。

## 依存

- 前に要るもの: なし

## 範囲

- 出す時期は `roadmap.md` の M1「依存」の (g) に従う。段 1 の子の順 1 を出す前（G-044 の外待ちの間）か、段 1 の子がすべて done になったあとに出す。
  段 1 の子の順の間と子どうしの間には入れない

- `readiness.md` の §1 の項（1-1〜1-6）を、M1 の文書（`roadmap.md`・`security.md`・`environment.md`・`tests/test-plan.md`）と読み合わせ、
  食い違いがあれば同じ変更で直す
- そのあと、`readiness.md` の冒頭（見出しの次の本文より前）に `- 確かめた M: M1` の行を足す
- R-058 の「決まった型の表」は `.ai/`・`standards/` に見当たらないので、表の形は変えない `[assumed]`
- 変えないもの: `mvp.md`・`status.md`・コード・`.github/`・`standards/`

## 受け入れ確認

- `readiness.md` に `- 確かめた M: M1` の行が 1 行だけある
- §1 の項が、M1 の文書と食い違わない
- `sh scripts/check.sh` が通る
