# YOH-059 R-031 取り込みの図の画像の書き込みと順が api.md・async.md と合わない
状態: done
M: M1
種類: 指摘の対応

## 目的

`.ai/reviews/0009-m1-design-docs-review.md` の R-031・R-045 を直す。取り込みの図が、`api.md`・`db.md`・`async.md` の画像の書き込みと
順に合っていない。

## 依存

- 前に要るもの: なし

## 範囲

- `.ai/api.md`: `image_path` を入れる書き込みとそのトランザクションの扱い、「カードを捨てる」の操作を足す
- `.ai/diagrams/capture-sequence.md`: ループを「OCR は順に裏で、保存と捨てるは利用者が押した順」に描き直す。R-045 の 4 点
  （30 枚を確かめる位置・⑥・`visible_calendars` を `SettingsRepository` から取る順・sweep の対象）を直す
- `.ai/db.md` の「画像」・`.ai/async.md` の ③・④ と食い違うところは同じ変更で直す
- 変えない: `.ai/mvp.md`・`.ai/roadmap.md`・`.ai/design/`・`.ai/status.md`・ADR

## 受け入れ確認

- `api.md` の `EntryRepository`（または `ImageStore`）に `image_path` を入れる書き込みがあり、トランザクションの扱いが書いてある
- `api.md` の操作の一覧に「カードを捨てる」がある
- 図のループが `async.md` の ③（1 枚目を先に出し、残りは裏で読む）と合う
- R-045 の 4 点が図と `api.md` で合う
- `sh scripts/check.sh` が通る
