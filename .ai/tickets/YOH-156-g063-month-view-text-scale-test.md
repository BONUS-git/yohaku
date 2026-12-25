# YOH-156 G-063 月表示の文字の大きさの widget テストを作る
状態: open
M: M2
種類: 実装
担当: ジョブ
親: なし

## 目的

- 月表示のマスの中の字だけ、端末の文字の倍率の上限を 1.0 にする扱い（`design/notes.md` の「文字」）を、widget テスト（TC-116）で確かめる。

## 依存

- 前に要るもの: `roadmap.md` の M1 の表のチケットがすべて done（M1 の受け入れ条件を満たしている）・YOH-082 が done（TC-116 が出す月表示の widget）

## 範囲

- TC-116 を `app/test/ui/month_view_text_scale_test.dart` に書く。通らなければ、月表示のマスの字に TextScaler の上限を入れる。
- `scripts/check.sh` の命令は変えない（`flutter test --no-pub` を動かす行は段 1 の子のチケットが足す）。
- 変えないもの: `.ai/mvp.md`・`.ai/status.md`・`standards/`・`.github/`・モック

## 受け入れ確認

- 受け持つ TC（TC-116）が `sh scripts/check.sh` から動き、通る
- `sh scripts/check.sh` が通る
