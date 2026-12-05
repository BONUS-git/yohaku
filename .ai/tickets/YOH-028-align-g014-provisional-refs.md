# YOH-028 G-014 を決定として指す CF-004・CF-006・CF-008 の書き方を暫定にそろえる
状態: done
M: M1
種類: 持ち越しの整理

## 目的

M1 に向かう `.ai/gaps.md` の行のうちチケットのないものを片づける。G-012 は `.ai/triage.md` の仕分け 4 の K-007
そのもので、YOH-025 の範囲（題に G-012 の子）と重なるため扱わず、次の G-014 を受け持つ。

`.ai/gaps.md` の G-014 の仕分けは「暫定」（M1 の依存・M2・M3 の受け入れ条件・`db.md` の説明が指す ADR は仮の既定で、
M1 の実装で見直す）。一方 `.ai/open-questions.md` の CF-004 は「`gaps.md` の G-014（決定）」と書き、CF-006・CF-008 は
G-014 を解決済みの決めた先として指している。この書き方を G-014 の仕分け（暫定）にそろえる。

このチケットは YOH-025 の「題に G-014」の子を兼ねる。

## 範囲

- `.ai/open-questions.md` の CF-004・CF-006・CF-008 の「扱い」の列を直す
  - 決めた先は、決まっているものを指す: CF-004 は `roadmap.md` の M1 の依存、CF-006 は ADR 0003、CF-008 は `gaps.md` の冒頭の決まり
  - G-014 は「仮の既定で M1 の実装で見直す（`gaps.md` の G-014。暫定）」として指す
  - CF-004 の 3 文書を書いたチケットを、実際に書いたもの（YOH-016 が `async.md`・`api.md`、YOH-020 が `features.md`）にする
- `.ai/gaps.md` の G-014 の行: 仕分けは「暫定」のまま。理由の列の残る作るものを今の状態に書き直し、出どころに YOH-028 を足す
- `.ai/tickets/YOH-025-unblock-k006-k007.md`: 題に G-014 の子をこのチケットとする（切る子は残り 7 枚）
- `.ai/INDEX.md` にこのチケットを載せる
- 決めないこと: 要回答は足さない（マスターにしか決められないことがない）。ADR は足さない（決定を変えない）
- 変えないもの: `brief.md`・`status.md`・`mvp.md`・`roadmap.md`・`triage.md`・ADR

## 受け入れ確認

- `.ai/open-questions.md` に「G-014（決定）」の文字列がない
- `.ai/open-questions.md` の CF-004・CF-006・CF-008 の行が、どれも「`gaps.md` の G-014。暫定」を含む
- CF-004 の行の決めた先が `roadmap.md` の M1 の依存で、3 文書を書いたチケットとして YOH-016 と YOH-020 を挙げ、「YOH-016 と仕分け」の文字列がない
- CF-006 の行の決めた先が ADR 0003 である
- CF-008 の行の決めた先が `gaps.md` の冒頭の決まりである
- `.ai/gaps.md` の G-014 の行の仕分けが「暫定」で、列が 5 つで、出どころに YOH-028 がある
- `.ai/gaps.md` の G-014 の行の理由に「作るものとして残るのは `open-questions.md` の書き方の直しだけ」の文字列がない
- `.ai/tickets/YOH-025-unblock-k006-k007.md` の「題に G-014」の項が YOH-028 を指す
- `.ai/INDEX.md` に `` `.ai/tickets/YOH-028-align-g014-provisional-refs.md` `` の行がある
- `sh scripts/check.sh` が通る
