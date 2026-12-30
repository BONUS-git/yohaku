# 0016 — Flutter の設定と統計の置き場はワークツリーの中にする

- 状態: 採用
- 日付: 2026-12-29

## 背景

- Flutter と Dart は、初めて動くとき（`flutter --version`・`pub get`・`flutter test`）に、設定と利用の統計の印を利用者のホームの下
  （`~/.config/flutter`・`~/.dart-tool` など）へ書き、統計を送ろうとする（G-025 の (a)）。
- ジョブが書けるのはワークツリーの中だけで、ホームの下には書けない（ADR 0010・`environment.md` のジョブの環境）。
  依存の置き場（`PUB_CACHE`）は YOH-075 でワークツリーの中にした。設定と統計の置き場がまだホームの下を指していた。
- 統計の送信は、ネットワークなしで動かす `check.sh` と、端末の外にデータを出さない方針（NFR-004）の外にある道具の通信だが、止められるなら止めたい。

## 決定

引数なしの `scripts/prepare.sh` と、`check.sh` から動く `scripts/checks/flutter_test.sh` は、Flutter・Dart を動かす前に
`HOME` と `XDG_CONFIG_HOME` をワークツリーの中の `.flutter-home/`（`.flutter-home/.config`）に向け、`FLUTTER_SUPPRESS_ANALYTICS=true` にする。
`.flutter-home/` は `.gitignore` に入れる。`pub get` のあとに `flutter precache --universal` を動かし、`flutter test --no-pub` が
ネットワークなしで動くようにする。点検は TC-131（`scripts/checks/tc131_prepare_flutter_home.sh`）。
仮想端末の台本 `scripts/e2e-build.sh`（YOH-175）も、APK を作るサブシェルの中だけで同じ置き場（`.flutter-home/`・`.pub-cache/`）を向ける。点検は TC-126。

## 理由

- 置き場を変えるだけで、ジョブの権限の中で Flutter・Dart が動く。ホームの下に何も書かない
- `check.sh` の命令を変えずに済むよう、`flutter test` は `scripts/checks/` の確かめの 1 ファイルの中で同じ置き場を向ける

## 代わりの案（選ばなかった理由）

| 案 | 選ばなかった理由 |
|---|---|
| `flutter config --no-analytics` だけ | 設定ファイルをホームの下に書くので、書けない環境では動かない |
| ホームの下に書く許可を取る | ジョブの権限の外（ADR 0010） |

## 影響

`environment.md` の §1・§2 と `gaps.md` の G-025 が、この状態を書く。ホームの下を指す `HOME` に頼る別の道具を `prepare.sh` の引数なしの準備に足すときは、
この置き場で動くか確かめる。
