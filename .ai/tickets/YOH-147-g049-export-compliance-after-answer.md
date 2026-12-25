# YOH-147 G-049 暗号の輸出の申告の答えに沿って行を閉じる
状態: open
M: M2
種類: 要回答の反映
担当: ジョブ

## 目的

- 暗号の輸出の申告の読みの要回答（OQ-012）にマスターが答えたあと、答えで変わる箇所をそろえ、`gaps.md` の G-049 を閉じる。

## 依存

- 前に要るもの: OQ-012（YOH-141 が足した要回答）が `open-questions.md` で「決定」になっている（マスターの答えを待つ）。`roadmap.md` の M1 の表のチケットがすべて done（M1 の受け入れ条件を満たしている）

## 範囲

- 答えが暫定（`ITSAppUsesNonExemptEncryption` = false）のとおりなら、ADR は足さない。違うなら、`Info.plist` の値・`security.md` の「ストアの審査の申告」・TC-104・ADR 0011 のバックアップの暗号化・`deploy/readiness.md`（1 節の暗号の輸出の申告の行・2 節の iOS の 6・3 節の OQ-012 の行）を答えにそろえる（ADR の決定が変わるなら、新しい ADR で置き換える）。
- `gaps.md` の G-049 を決定にし、理由に `残りはない` と決めた先を書く。
- 答えに書かれていない細部は `[assumed]` の既定で決める。新しい要回答は 1 件まで。
- 変えないもの: `.ai/mvp.md`・`.ai/status.md`・`standards/`・`.github/`

## 受け入れ確認

- 答えで変わる箇所（`Info.plist` の値・`security.md`・TC-104・ADR 0011・`deploy/readiness.md` の 1 節の暗号の輸出の申告の行・2 節の iOS の 6・3 節の OQ-012 の行）が答えにそろっている（暫定のとおりなら、そのとおりと書いてある）
- `gaps.md` の G-049 の行が「決定」で、理由に `残りはない` がある
- `sh scripts/check.sh` が通る
