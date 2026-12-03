# 図: 開発ロードマップ

- 対応する FR: FR-001〜FR-038（すべて M1）
- 対応する ADR: 0001（M1 の範囲の FR-002・FR-038）
- 対応する文書: `roadmap.md`・`mvp.md`・`gaps.md`
- 確かめた M: M1

```mermaid
flowchart LR
    design["設計文書<br/>architecture・db・security<br/>environment・tests/test-plan"]
    review["設計のレビュー<br/>reviews/NNNN-題.md"]
    s1["M1 段 1<br/>エントリ・月表示・手入力<br/>FR-001〜008・031〜034"]
    s2["M1 段 2<br/>画像取り込み<br/>FR-025〜030・037・038"]
    s3["M1 段 3<br/>カレンダーの予定<br/>FR-021〜024<br/>ここで中心の体験が通る"]
    s4["M1 段 4<br/>定期項目と単発の予定<br/>FR-009〜020・035"]
    s5["M1 段 5<br/>書き出しと仕上げ<br/>FR-036"]
    verify["動作確認<br/>report.md の「動作確認」の節<br/>deploy/readiness.md"]
    m2["M2<br/>MVP の後の検討<br/>G-003〜G-006"]
    m3["M3<br/>将来の拡張<br/>G-007〜G-011"]
    design --> review --> s1 --> s2 --> s3 --> s4 --> s5 --> verify --> m2 --> m3
```
