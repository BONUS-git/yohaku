# YOH-098 R-056 ジョブの環境の Flutter と Xcode が確かめられていない
状態: done
M: M1
種類: 指摘の対応

## 目的

R-056（中。`.ai/reviews/0011-phase-evaluation-2026-12-17.md`）への対応。`.ai/environment.md` の「マスターが用意するもの」の表で、
場所が「ジョブ [assumed]」の行（Flutter SDK・Xcode・CocoaPods・Android SDK・JDK 17）が確かめられていない。

## 依存

- 前に要るもの: なし

## 範囲

- 表の場所が「ジョブ」の行（Flutter SDK・Xcode・CocoaPods・Android SDK・JDK 17）について、ジョブの環境で確かめ方のコマンドを動かし、
  ネットワークの有無も記録する: `flutter --version`・`xcodebuild -version`・`pod --version`・`java -version`、
  Android SDK は `sdkmanager --version` か `$ANDROID_HOME` の有無
- 結果を `.ai/environment.md` の同じ表のジョブの行に書く。ある道具は主版を、ない道具は「マスターの用意が要る」を書く。
  表の 5 列の形は変えない。利用者名を含む絶対パスを書かない
- 場所が「CI」の行（秘書の CI の側。G-025 の (d)）は確かめられないので変えない
- このチケットを `.ai/roadmap.md` の「着手の前に済ませるチケット」の表に、条件を付けずに足す（段 1 の最初の子は、その表がすべて done に
  なってから着手する）
- ない道具が 1 つでもあれば、マスターの用意を `[外待ち]` の `.ai/gaps.md` の行（向かう M は M1）にし、
  `.ai/roadmap.md` の「段 1 の子チケット」の表の YOH-080 の行の「前に要るもの」にその G-NNN を足す
- `.ai/environment.md` §2 に、ネットワークありで一度 `prepare.sh` を動かしたあとの再実行を、ジョブの中で確かめられるかを書く
- 変えないもの: `scripts/`・`.github/`・コード・`mvp.md`・`status.md`・環境の表の CI の行

## 受け入れ確認

- `environment.md` の「マスターが用意するもの」の表で、場所がジョブの行（Flutter SDK・Xcode・CocoaPods・Android SDK・JDK 17）に
  「[assumed]」がなく、確かめた版か「マスターの用意が要る」が書いてある
- 同じ表の場所が CI の行は、このチケットの前と同じ
- roadmap の「着手の前に済ませるチケット」の表にこのチケットの行がある
- 「マスターの用意が要る」の行（Flutter SDK）には `[外待ち]` の gaps の行（G-044）があり、その G-044 が roadmap の YOH-080 の行の「前に要るもの」にある
- `environment.md` §2 に、ジョブの環境のネットワークの有無と、`prepare.sh` の再実行を確かめられるかが書いてある
- `sh scripts/check.sh` が通る
