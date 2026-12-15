# YOH-058 R-028 設計の文書を読むレビューがなく、新しい図が見直されていない
状態: done
M: M1
種類: 指摘の対応

## 目的

M1 の「依存」は設計のレビューを求めている。けれども `.ai/reviews/` にあるのは秘書の段階の評価の写しだけで、
M1 の設計の文書を互いに照らしたレビューがない。新しい図 5 つと `.ai/features.md` の「画面との対応」は、
別の目で見られていない（`.ai/reviews/0008-phase-evaluation-2026-12-16.md` の R-028・E-032）。

## 依存

- 前に要るもの: なし。`roadmap.md` の M1 の表には入れない、表の外のチケット

## 範囲

- 新しいレビュー `.ai/reviews/0009-m1-design-docs-review.md` を書く（マスターの指示のファイル名。番号はほかのレビューと重ならない）
- 対象（設計の文書は上の一覧に加えて `.ai/requirements.md`・`.ai/roadmap.md`・採用中の ADR を読む）:
  - 図 5 つ: `.ai/diagrams/usecase.md`・`.ai/diagrams/components.md`・`.ai/diagrams/capture-sequence.md`・
    `.ai/diagrams/er.md`・`.ai/diagrams/occurrence-states.md`
  - 文書（`roadmap.md` の M1「依存」の設計文書のすべて）: `.ai/architecture.md`・`.ai/environment.md`・
    `.ai/db.md`・`.ai/async.md`・`.ai/api.md`・`.ai/security.md`・`.ai/tests/test-plan.md`・
    `.ai/features.md` の全体（「画面との対応」を含む）・`.ai/design/notes.md` の全体（「デザインの決まり」を含む）・
    `.ai/design/mock/a-paper-gray/` のモック
  - このレビューが、M1「依存」の設計のレビューにあたる。対象に入らない設計文書はない
- 照らすこと（レビューに「照らしたこと」の節を置き、1 つずつ結果を書く）:
  - architecture.md・environment.md ↔ ADR・security.md・tests/test-plan.md（技術・環境の名前と値）
  - 図 ↔ db.md（テーブル・キー・制約）
  - 図 ↔ async.md・api.md（名前と呼ぶ順）
  - occurrence-states ↔ db.md・ADR 0003・ADR 0006
  - usecase ↔ features.md
  - api.md・async.md ↔ security.md
  - 設計文書 ↔ tests/test-plan.md
  - 「画面との対応」↔ notes.md・モック
- 指摘の番号は `R-NNN`。0008 に R-030 まであるので R-031 から（`[assumed]`）。区別・「出どころ: R-028」・扱いを持たせる。
  重大・中には、同じ変更で `# YOH-NNN R-NNN <題>` のチケットを `open` で切る。
  軽微の扱いは、直さない理由か、G-NNN（または切ったチケット）のどれかにする。このチケットでは対象の文書を
  直さないので、「直した」は使わない
- 変えない文書: 対象の設計の文書と図の中身・`.ai/mvp.md`・`.ai/roadmap.md`・`.ai/design/`・`.ai/status.md`・
  既存のレビュー・ADR・`scripts/`
- 地図 `.ai/INDEX.md` に、新しいレビューと切ったチケットの行を足す

## 受け入れ確認

- `.ai/reviews/0009-m1-design-docs-review.md` があり、番号がほかのレビューと重ならない
- 「対象」の節に、範囲の図と文書（architecture.md・environment.md・features.md 全体・design/notes.md 全体・
  モックを含む）のパスがすべてある
- 「照らしたこと」の 8 行のどれにも結果がある
- 軽微の指摘の扱いが、直さない理由か G-NNN（またはチケット）のどれかである
- 指摘ごとに区別・出どころ・扱いがある
- 重大・中の指摘ごとのチケットが `.ai/tickets/` にあり、1 行目に R-NNN、2 行目に状態がある
- 差分に、対象の設計の文書と図の変更がない
- `.ai/INDEX.md` に、新しいレビューと切ったチケットのパスがある
- `sh scripts/check.sh` が通る
