# YOH-122 段 1 の前提: ジョブの環境で Flutter SDK が動かないことを要回答にする
状態: done
M: M1
種類: 要回答の反映
担当: ジョブ
親: なし
依存: なし

## 目的
条件 1（M1 の Flutter の実装が進むこと）を止めているものを解く。M1 の Flutter の実装のチケットは、ジョブの環境で Flutter SDK が動かず進まない。事実は 3 つ。
- YOH-080 は `scripts/prepare.sh` の Flutter の準備で失敗し、取り下げになった
- YOH-107 は 2 回、2 つのやり方で直しても通らず、取り下げになった
- 失敗の出力には、`.flutter-sdk/` ではなく Homebrew の Flutter の道が出ていた

ジョブにも秘書の変更にも直せない環境の問題なので、マスターに選んでもらう要回答（OQ-008）にする。

## 依存
- 前に要るもの: なし

## 読んでわかったこと
残るブランチ `feature/yoh-107-g044-confirm-flutter-sdk-in-job` と `…-f…`、ADR 0010・`.ai/environment.md`・`.ai/retros.md` から。
- ADR 0010 の決定の 2: `.flutter-sdk/` に同じ版がないとき、PATH の flutter が同じ版で使えればそれを使う
- `scripts/prepare.sh` の `sdk_problem` は、版を比べる前に PATH の flutter で `--version` を動かす。`.flutter-sdk/` がない新しいワークツリーでは、PATH にある Homebrew の Flutter（ワークツリーの外）が必ず動く
- 1 本目のブランチは `prepare.sh` を PATH の flutter を使わない形に直し、`.flutter-version` を Homebrew の版に合わせた。ジョブの開始時には作った人のわからない `.flutter-sdk/` がもうあった。新しいワークツリーで `prepare.sh` が `.flutter-sdk/` を作るところは確かめていない
- 2 本目のブランチは台本を変えず、`.flutter-version` を開発機と違うパッチの版にした。ジョブの Bash では `check.sh` しか動かせず、点検の結果を見られなかった
- `retros.md`: ジョブの道具は、生の `flutter --version` も `sh scripts/prepare.sh` も断ることがある

推測（失敗の記録が手元になく、どれかは絞れない）:
- (a) 上の `--version` の呼び出しか決定の 2 の道で Homebrew の SDK が動き、ワークツリーの外に書こうとして落ちた
- (b) ジョブの環境の変数や Homebrew の shim のせいで、`.flutter-sdk/` の flutter を動かしても Homebrew の SDK が使われた
- (c) もとからあった `.flutter-sdk/` が Homebrew の SDK を指していた
- (d) どちらのブランチも、ジョブの道具が `prepare.sh` と点検を断り、ジョブの中で確かめられなかった。直しが効かなかったのではなく、確かめられなかった可能性がある

## 範囲 `[assumed]`
- `.ai/open-questions.md` に OQ-008 を足す（本文に `- 止める M: M1`・選択肢・影響の範囲）
- 答えを待つチケットは YOH-081〜085・YOH-088・YOH-103。どれも `check.sh` から `flutter test` を動かす TC を受け持つので、「前に要るもの」に OQ-008 を足す
- YOH-104・YOH-105 は Python で plist・pbxproj・`pubspec.lock` を点検するだけで flutter のコマンドを使わないので外す（`roadmap.md` の表で YOH-080 か段 1〜4 を待つので、間接に止まる）
- `親: なし` にする理由: YOH-033 は `roadmap.md` の「段 1 の子チケット」の表の 7 枚の親だけで、YOH-122 を子にするとその表と YOH-033 の依存も変わる
- 答えで覆りうる書き換えを、ほかの文書に広げない。変えないもの: ADR・`scripts/`・`app/`・`.ai/roadmap.md`・`.ai/environment.md`・`.ai/gaps.md`・`.ai/retros.md`・`.ai/mvp.md`・`.ai/status.md`

## 受け入れ確認
- `.ai/open-questions.md` に OQ-008 の節がある
- 節に `- 止める M: M1` の行と、選択肢が 2 つ以上と、待つチケットの ID の一覧が書かれている
- 待つチケットの「前に要るもの」に OQ-008 の番号がある
- `.ai/INDEX.md` に YOH-122 の行がある
- `sh scripts/check.sh` が通る
