# 図: 開発ロードマップ

- FR: FR-001〜FR-038
- ADR: 0001
- 確かめた M: M1

FR-001〜FR-038 はすべて M1。ADR 0001 は M1 の範囲の FR-002・FR-038 にかかわる。対応する文書は `roadmap.md`・`mvp.md`・`gaps.md`。

```mermaid
flowchart LR
    design["設計文書<br/>architecture・db・security<br/>environment・tests/test-plan"]
    review["設計のレビュー<br/>reviews/NNNN-題.md"]
    impl["M1 の実装<br/>FR-001〜FR-038<br/>自動テストは scripts/check.sh"]
    verify["動作確認<br/>report.md の「動作確認」の節<br/>deploy/readiness.md"]
    m2["M2<br/>MVP の後の検討<br/>G-003〜G-006"]
    m3["M3<br/>将来の拡張<br/>G-007〜G-011"]
    design --> review --> impl --> verify --> m2 --> m3
```
