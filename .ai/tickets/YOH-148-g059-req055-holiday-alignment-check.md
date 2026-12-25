# YOH-148 G-059 REQ-055 の土日祝の扱いのそろえを確かめる
状態: done
M: M2
種類: 持ち越しの整理
担当: ジョブ

## 目的

- `allocation.md` の REQ-055 の文は、土日祝の調整を M2 で入れる前提を残している。秘書が REQ-055 を「M2 でも作らない」にそろえたあと、関係する行が同じ決定になっているか確かめる。

## 依存

- 前に要るもの: 秘書が `allocation.md` の REQ-055 を直してある

## 範囲

- `.ai/allocation.md` は読むだけで変えない。次の行を照らす: REQ-055・REQ-144・PRE-047・PRE-060・FR-040・`requirements.md` の土日祝の行・G-004・TC-111・TC-115。
- 結果を `gaps.md` の G-059 の理由に書く。
- 変えないもの: `.ai/mvp.md`・`.ai/status.md`・`standards/`・`.github/`・`.ai/allocation.md`

## 受け入れ確認

- REQ-055 に、M2 で調整を作る前提の文がない
- 照らした行がすべて同じ決定になっている
- `gaps.md` の G-059 の理由に照らした結果がある
- `sh scripts/check.sh` が通る
