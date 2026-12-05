# YOH-042 G-031 environment.md の用意するものの表を今の状態にそろえる
状態: done
M: M1
種類: 持ち越しの整理

## 目的

`.ai/gaps.md` の G-031（レビュー 0004 の R-018）に対応する。`.ai/environment.md` の最後の節「## マスターが用意するもの」の
表を今の状態にそろえ、秘書がこの表を読んでマスターにチケットを出すとき（DLG-20）に、待つ先を結び付けられるようにする。
`.ai/` の文書だけの直しで、コードと `scripts/` は変えない。

## 範囲

- `.ai/environment.md` の「## マスターが用意するもの」
  - Flutter SDK・Xcode・CocoaPods・Android SDK・JDK 17 の「待つチケット」を「題に G-025 を含む段 1 のチケット（未起票）」
    から YOH-033 にする
  - 「場所」が「開発機（マスター）」の iOS の実機・Android の実機・Apple ID の 3 行を表から外し、表の下の箇条書き
    「マスターの手元で用意するもの」に、主版・確かめ方・待つもの（段 1 の動作確認・YOH-018・YOH-019）を残して移す `[assumed]`
  - 節の前書きの「開発機（マスター）」の説明を、表の場所はジョブか CI だけで手元のものは箇条書きにある、という説明にする
  - 表の 5 列の見出しと 1 列目の 5 つの道具は `scripts/check_environment.sh` の点検のまま残し、この節を文書の最後の節のままにする
- `.ai/gaps.md` の G-031 の行を「決定」にし、理由を今の状態に書き直し、出どころに YOH-042 を足す
- `.ai/INDEX.md` のチケットの一覧に YOH-042 の行を足す
- 食い違えば同じ変更で直す文書: `.ai/architecture.md` の「マスターが用意するもの（道具・実機・Apple ID）の一覧は
  `environment.md` の「マスターが用意するもの」」の行（129 行目）。実機と Apple ID は同じ節の箇条書きに残るので食い違わず、直さない
- 変えないもの: `.ai/brief.md`・`.ai/mvp.md`・`.ai/status.md`・`.ai/triage.md`・`scripts/`・ADR

## 受け入れ確認

- `.ai/environment.md` に「未起票」と「開発機（マスター）」の文字がない
- `.ai/environment.md` の「## マスターが用意するもの」の表で、Flutter SDK・Xcode・CocoaPods・Android SDK・JDK 17 の
  「待つチケット」が YOH-033 である
- 同じ表の「場所」の列が、どの行もジョブか CI（「ジョブ」「ジョブと CI」）だけである
- 同じ節の表の下の箇条書き「マスターの手元で用意するもの」に、iOS の実機・Android の実機・Apple ID があり、それぞれに
  主版・確かめ方・待つもの（段 1 の動作確認・YOH-018・YOH-019）がある
- 「## マスターが用意するもの」が `.ai/environment.md` の最後の `## ` の節で、その表の見出しが
  「道具・主版・場所・確かめ方・待つチケット」の 5 列のままである
- `.ai/gaps.md` の G-031 の行の仕分けが「決定」で、出どころに YOH-042 がある
- `.ai/INDEX.md` のチケットの一覧に `.ai/tickets/YOH-042-align-environment-provides-table.md` の行がある
- `sh scripts/check.sh` が通る
