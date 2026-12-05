# YOH-026 R-015 environment.md に『マスターが用意するもの』の表がない
状態: open
M: M1
種類: 指摘の対応

## 目的

レビュー 0003 の R-015 に対応する。`.ai/environment.md` の最後の節を『## マスターが用意するもの』の表にし、秘書が
読み取ってマスターにチケットを出せる形（DLG-20）にする。段 1 で使う `flutter test` を、ジョブと CI の側に用意する
手配を始められるようにする。

## 範囲

- `.ai/environment.md` の末尾（§5 のあと）に `## マスターが用意するもの` の節を足し、文書の最後の節にする
- その節に、列が「道具」「主版」「場所」「確かめ方」「待つチケット」の 5 つの表を置く。行は §1 の道具ごと:
  Flutter SDK・Xcode・CocoaPods・Android SDK・JDK 17。場所は「ジョブ」か「CI」、確かめ方は `<道具> --version` の形、
  待つチケットは題に G-025 を含む段 1 のチケットなど
- `scripts/check_environment.sh` に点検を足す: `## マスターが用意するもの` の節が文書の最後の `## ` の節であることと、
  表の見出しの行が上の 5 列であること
- `scripts/test_check_environment.sh` に、節がない・最後の節でない・列が違うときに点検が失敗するテストを足す
- 自分で決めた細部（主版の値・場所の振り分け）に `[assumed]` を付ける
- 変えないもの: `brief.md`・`status.md`・`.github/`

## 受け入れ確認

- `.ai/environment.md` の最後の `## ` の見出しが `## マスターが用意するもの` である
- その節の表の見出しの行が「道具」「主版」「場所」「確かめ方」「待つチケット」の 5 列で、Flutter SDK・Xcode・CocoaPods・
  Android SDK・JDK 17 の行がある
- `scripts/check_environment.sh` が、この節が最後にあることと表の 5 列を確かめる
- `scripts/test_check_environment.sh` に、節がないとき・最後の節でないとき・列が違うときに点検が失敗することを確かめるテストがある
- `sh scripts/check.sh` が通る
