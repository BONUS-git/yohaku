# YOH-062 R-034 構成図に画像のファイルがなく差し替え口を 2 つだけと書いている
状態: done
M: M1
種類: 指摘の対応

## 目的

`.ai/reviews/0009-m1-design-docs-review.md` の R-034・R-047 を直す。構成図に画像のファイル（`images/`）がなく、
差し替え口が 2 つだけと書かれている。構成と技術の言葉もずれている。

## 依存

- 前に要るもの: なし

## 範囲

- `.ai/diagrams/components.md`: 画像のファイル（`ImageStore`）を足し、暗号化・バックアップの点線を結ぶ。8 行目の差し替え口の書き方を
  `api.md` に合わせる
- `.ai/architecture.md`・図・`api.md` の部品の名前をそろえる（R-047）
- ADR 0004 は直さない。決定の本文は合っており、言葉のずれは architecture.md と図の側で直すため
- 変えない: `.ai/mvp.md`・`.ai/roadmap.md`・`.ai/design/`・`.ai/status.md`・ADR

## 受け入れ確認

- 構成図に画像のファイルがあり、暗号化（ADR 0007）とバックアップ（ADR 0008）に結ばれている
- 図の差し替え口の説明が `api.md` の差し替え口の一覧と合う
- 部品の名前が architecture.md・図・`api.md` で同じ
- `sh scripts/check.sh` が通る
