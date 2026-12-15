# YOH-057 地図 INDEX.md に .ai/ のすべての文書と図を決まった書き方で載せる
状態: done
M: M1
種類: 地図と図

## 目的

固定コードの点検（check:consolidation）が地図の切れと漏れの件数を出せず、条件 7 を確かめられない。
地図を、点検が読む書き方（`.ai/` から始まるパスのバッククォート）にそろえる。

## 依存

- 前に要るもの: なし。`roadmap.md` の M1 の表には入れない、表の外のチケット

## 範囲

- `.ai/` の下のすべてのファイルを `.ai/INDEX.md` の行と照らす（漏れ 0・切れ 0。足すのはこのチケットの行）
- 地図の各行のパスを `.ai/` から始まるバッククォートで書く。説明の中のパスも同じにし、リンクは使わない
- 評価の記録（`.ai/reviews/NNNN-phase-evaluation-*.md`）は評価ごとの行を置かず、`.ai/reviews/` を指す 1 行にする。
  `scripts/check_roadmap.sh` が `reviews/*.md` も地図に載ることを求めるので、その 1 行の中に各ファイルのパスを並べる（`[assumed]`）
- 「知りたいこと」の表の評価の行も、その 1 行を指す形にそろえる
- 状態の写しの列は作らない
- 変えない文書: `.ai/mvp.md`・`.ai/design/mock/`・`.ai/design/notes.md`・`.ai/status.md`・`.ai/triage.md`・
  YOH-056 のチケット・`scripts/`

## 受け入れ確認

- `.ai/INDEX.md` の行が指すパス（バッククォートの `.ai/…`）がすべて存在する
- `.ai/` の下の各ファイルのパスが `.ai/INDEX.md` にバッククォートで出てくる（評価の記録は `.ai/reviews/` の行の中）
- `.ai/INDEX.md` のバッククォートのパスに、`.ai/` で始まらないものがない
- `sh scripts/check.sh` が通る
