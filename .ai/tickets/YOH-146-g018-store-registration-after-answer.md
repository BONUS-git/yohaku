# YOH-146 G-018 ストアの開発者の登録の答えに沿って行を閉じる
状態: open
M: M2
種類: 要回答の反映
担当: ジョブ

## 目的

- ストアの開発者の登録の要回答（YOH-135 が足す OQ）にマスターが答えたあと、答えに沿って `deploy/readiness.md` と `architecture.md` の「費用とアカウント」をそろえ、`gaps.md` の G-018 を閉じる。

## 依存

- 前に要るもの: YOH-135 が足した OQ が `open-questions.md` で「決定」になっている（マスターの答えがある）。`roadmap.md` の M1 の表のチケットがすべて done（M1 の受け入れ条件を満たしている）

## 範囲

- `deploy/readiness.md` と `architecture.md` の「費用とアカウント」を、答えにそろえて同じ内容にする。実際の ID・アカウント名は書かない。
- `gaps.md` の G-018 を決定にし、理由に `残りはない` と決めた先を書く。
- 答えに書かれていない細部は `[assumed]` の既定で決める。新しい要回答は 1 件まで。
- 変えないもの: `.ai/mvp.md`・`.ai/status.md`・`standards/`・`.github/`

## 受け入れ確認

- `deploy/readiness.md` と `architecture.md` の「費用とアカウント」が、答えにそろい、同じ内容
- `gaps.md` の G-018 の行が「決定」で、理由に `残りはない` がある
- `sh scripts/check.sh` が通る
