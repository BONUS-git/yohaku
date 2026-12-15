# YOH-052 端末・部品の構成・主な技術を 1 つの ADR の決定の節にそろえる
状態: done
M: M1
種類: 決定

## 目的

条件 4 の点検は「`.ai/adr/` に、決定の節（`## 決定`）で端末と部品の構成・主な技術の 3 つを決めた ADR が 1 つある
（節に「端末」「部品」「技術」の語と中身がある）」ことを求める。ADR 0004 の `## 決定` には、対象の OS・部品の数・
主な技術の中身がすでにあるが、「技術」の語と 3 つの区分がないため、点検が満たされない。

決定の中身は変えないので、新しい ADR は作らず、0004 の `## 決定` の節の中で、今の決定を「端末」「部品」「技術」に書き分ける。

## 依存

- 前に要るもの: なし。`roadmap.md` の M1 の表には入れない、表の外のチケット

## 範囲

- `.ai/adr/0004-flutter-on-device-stack.md` の `## 決定` の節の中だけを変える。題・状態・日付・ほかの節は変えない
- `.ai/INDEX.md`: このチケットの行を足す
- 変えない文書: `mvp.md`・`roadmap.md`・`design/`・`brief.md`・`status.md`・`triage.md`・`architecture.md`・図・
  ほかの ADR・`scripts/`

## 受け入れ確認

- `.ai/adr/0004-flutter-on-device-stack.md` の `## 決定` の節に `### 端末`・`### 部品`・`### 技術` がある
- 端末の項に、対象の OS（iOS と Android）と、端末に入れるアプリで Web（ブラウザ）では動かさないことが書かれている
- 部品の項に、部品の数（端末の上のアプリ 1 つ・サーバーと定時の処理は持たない）とアプリの中の構成が書かれている
- 技術の項に、Dart・Flutter・Swift・Kotlin、SQLite・drift、PP-OCR・ONNX Runtime Mobile、EventKit・CalendarContract が書かれている
- 0004 の状態は `採用` のままで、新しい ADR を足していない
- `.ai/INDEX.md` にこのチケットの行がある
- `sh scripts/check.sh` が通る
