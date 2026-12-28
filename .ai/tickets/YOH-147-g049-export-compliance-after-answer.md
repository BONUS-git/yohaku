# YOH-147 G-049 暗号の輸出の申告の答えに沿って行を閉じる
状態: done
M: M2
種類: 要回答の反映
担当: ジョブ

## 目的

- 暗号の輸出の申告の読み（OQ-012）の答えで変わる箇所をそろえ、`gaps.md` の G-049 を閉じる。

## 依存

- 前に要るもの: OQ-012 が `open-questions.md` で「決定」になっている（このチケットは文書を答えにそろえるだけで、アプリの実装に触れないので、M1 の完了は待たない）

## 範囲

- 答えは暫定（`ITSAppUsesNonExemptEncryption` = false）のとおり。ADR は足さない。`security.md`・`deploy/readiness.md`（1 節の暗号の輸出の申告の行・2 節の iOS の 6・3 節）・ADR 0011 の参照を、OQ-012 で決まった形に書く。
- `gaps.md` の G-049 を決定にし、理由に `残りはない` と決めた先を書く。
- 変えないもの: `.ai/mvp.md`・`.ai/status.md`・`standards/`・`.github/`・`Info.plist`・TC-104

## 受け入れ確認

- `security.md`・`deploy/readiness.md`・ADR 0011 が、OQ-012 で決まった false のままの形にそろっている
- `gaps.md` の G-049 の行が「決定」で、理由に `残りはない` がある
- `sh scripts/check.sh` が通る
