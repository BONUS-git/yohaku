# 図: 開発ロードマップ

- FR: FR-001〜FR-038
- ADR: 0001, 0003, 0004
- 確かめた M: M1

FR-001〜FR-038 はすべて M1 で、M1 の実装は `roadmap.md` の「実装の段」の段 1〜5 の順に進める。ADR 0001 は段 1・段 2 の
FR-002・FR-038、ADR 0003 は段 4 の定期項目、ADR 0004 は段 1〜段 5 のすべての段の技術スタックにかかわる。対応する文書は `roadmap.md`・`mvp.md`・`gaps.md`。
設計文書の箱は、`roadmap.md` の M1 の「依存」の「着手の前に済ませるチケット」（`種類:` が実装でない open の
チケット）を、そこに書いた順に done にすることも含む。

```mermaid
flowchart LR
    design["設計文書<br/>architecture・db・async・api<br/>features・security<br/>environment・tests/test-plan<br/>種類が実装でない open のチケットを done に"]
    review["設計のレビュー<br/>reviews/NNNN-題.md"]
    s1["段 1<br/>エントリ・月表示・手入力<br/>FR-001〜008・031〜034"]
    s2["段 2<br/>画像取り込み<br/>FR-025〜030・037・038"]
    s3["段 3<br/>カレンダーの予定<br/>FR-021〜024<br/>中心の体験が通る"]
    s4["段 4<br/>定期項目と単発の予定<br/>FR-009〜020・035"]
    s5["段 5<br/>書き出しと通しの確認<br/>FR-036"]
    verify["動作確認<br/>report.md の「動作確認」の節<br/>deploy/readiness.md"]
    m2["M2<br/>MVP の後の検討<br/>G-003〜G-006"]
    m3["M3<br/>将来の拡張<br/>G-007〜G-011"]
    design --> review --> s1 --> s2 --> s3 --> s4 --> s5 --> verify --> m2 --> m3
```
