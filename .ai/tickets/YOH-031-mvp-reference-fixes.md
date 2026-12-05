# YOH-031 G-019 mvp.md の範囲を変えない参照の直し 2 つ
状態: open
M: M1
種類: 持ち越しの整理

## 目的

`.ai/triage.md` の K-006 と `.ai/gaps.md` の G-019 に対応する。`.ai/mvp.md` の範囲を変えない参照の直し 2 つを行う。YOH-025 の子。

## 範囲

- `mvp.md` は確かめ済みで、直すと確認が外れるので、`mvp.md` の直しはこの 2 つだけの変更で出す（YOH-025 の変更やほかのチケットの変更に入れない）。
  同じ変更に入れてよいのは、下の `gaps.md` の G-019 の行と `open-questions.md` の CF-005・CF-007 の行と、このチケットの状態だけ
- `.ai/mvp.md` の「未確定」の表から技術スタックを外す（決めた先は ADR 0004・G-001。CF-007）
- `.ai/mvp.md` の「M1 の完了の目安」の「両 OS で公開できる状態」の項に NFR-001 を添える（CF-005）
- `.ai/gaps.md` の G-019 を「決定」にする
- `.ai/open-questions.md` の CF-005・CF-007 を解決済みにする
- 変えないもの: `mvp.md` の範囲（M1 に入れる FR・入れない FR・最初に通す一連の流れ・非機能要件）・`brief.md`・`status.md`・ADR

## 受け入れ確認

- `.ai/mvp.md` の「未確定」の表に技術スタックがない
- `.ai/mvp.md` の「M1 の完了の目安」の「両 OS で公開できる状態」の項に NFR-001 がある
- `.ai/mvp.md` の「M1 に入れる FR」は FR-001〜FR-038 のままである
- `.ai/gaps.md` の G-019 の行の仕分けが「決定」である
- `.ai/open-questions.md` の CF-005・CF-007 が解決済みである
- `sh scripts/check.sh` が通る
