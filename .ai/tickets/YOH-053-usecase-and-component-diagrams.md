# YOH-053 R-024 ユースケース図がなく、構成図が別にない
状態: done
M: M1
種類: 指摘の対応

## 目的

達成の条件は、Mermaid のユースケース図とコンポーネント図が別々にあることを求める。けれども `.ai/diagrams/` には
`architecture.md`（構成の flowchart）と `roadmap.md` しかなく、中心の体験を利用者の側から見たユースケース図がない
（レビュー 0007 の R-024・E-028）。

## 依存

- 前に要るもの: なし。`roadmap.md` の M1 の表には入れない、表の外のチケット

## 範囲

- `.ai/diagrams/usecase.md` を作る。登場人物は利用者・端末のカレンダー・カメラ。ユースケースは `features.md` の
  F-01〜F-09。Mermaid にユースケース図の型がないので、`flowchart LR` で描く `[assumed]`
- `.ai/diagrams/components.md` を作る。`diagrams/architecture.md` の図の部品と、差し替え口の `EventSource`・`TextRecognizer` を描く
- `diagrams/architecture.md` は `components.md` と中身がすべて重なるので `components.md` に寄せて消し、地図の db・async・api の
  3 行の図の列は、構成図で兼ねずに `なし` にする（向ける図は YOH-054 が作る）`[assumed]`
- どちらの図にも `- FR:`・`- ADR:`・`- 確かめた M: M1` の行と ```mermaid のブロックを置く
- `.ai/INDEX.md` の「知りたいこと」の表と「文書と図の一覧」に 2 つの図を載せる
- 変えない文書: `mvp.md`・`roadmap.md`・`design/`・`brief.md`・`status.md`・ADR・`scripts/`

## 受け入れ確認

- `.ai/diagrams/usecase.md` と `.ai/diagrams/components.md` があり、どちらにも ```mermaid のブロックと
  `- FR:`・`- ADR:`・`- 確かめた M: M1` の 3 つの行がある
- `usecase.md` に、利用者・端末のカレンダー・カメラの 3 つの登場人物と、F-01〜F-09 のすべてがある
- `components.md` に `EventSource` と `TextRecognizer` がある
- `.ai/INDEX.md` の「知りたいこと」の表と「文書と図の一覧」の両方に、2 つの図がある
- `sh scripts/check.sh` が通る
