# YOH-164 G-044 ジョブの PATH から Homebrew の Flutter を外す（OQ-008。マスターの用意）
状態: done
M: M1
種類: 実装
担当: マスター
親: なし
依存: なし

## 目的

- ジョブの環境の PATH から Homebrew の Flutter を外す（OQ-008。決定）。PATH の Homebrew の SDK はワークツリーの外の `bin/cache/` に書けず動かないため、`.flutter-sdk/` のないワークツリーでは `prepare.sh` が PATH の flutter を使わず、公式の配布から取って `.flutter-sdk/` に入れる段（ADR 0010 の決定の 3）に進める必要がある。
- これはマスターの側の用意で、ジョブは作れない。YOH-123 が待つ。

## 依存

- 前に要るもの: なし
- 設計の文書: `.ai/open-questions.md` の OQ-008、`.ai/gaps.md` の G-044、`.ai/environment.md` の「マスターが用意するもの」の箇条書き、`.ai/adr/0010-provision-flutter-sdk-in-worktree.md`

## 受け持つ TC

なし（ジョブの環境の用意。ジョブの中で動くことの確かめは YOH-123）

## 範囲

マスターがすること `[assumed]`:

1. ジョブの環境の PATH から Homebrew の Flutter を外す
2. `.flutter-sdk/` がないワークツリーで `command -v flutter` が何も出さないことを確かめる
3. 確かめた日と結果を秘書に伝える（秘書がこのチケットの「確かめた結果」に書く）

- ジョブが作るものはない
- 受け入れ確認を YOH-123 の結果（`environment.md` §2）にしない `[assumed]`。YOH-123 がこのチケットを待つので、互いを待つ輪になるため
- 変えないもの: `scripts/prepare.sh`・ADR 0010・OQ-008 の決定の中身

## 受け入れ確認

- このチケットに「## 確かめた結果」の節があり、確かめた日（YYYY-MM-DD）がある
- その節に、`.flutter-sdk/` がないワークツリーの PATH で `command -v flutter` の出力が空だったことが書かれている
- その節に、利用者の名前・アカウント・ホームの下の絶対パスがない

## 確かめた結果

- 確かめた日: 2026-12-27
- 秘書の設定で、このプロジェクトのジョブの PATH から `flutter` と `dart` を外した。機械に入っている Flutter はそのまま
- `.flutter-sdk/` がないワークツリーの PATH で、`command -v flutter` と `command -v dart` の出力は空だった（準備・確かめと、実装の担当の道具の両方）
- 同じ PATH で、`app/.flutter-version` を仮に置いて `sh scripts/prepare.sh` を動かすと、公式の配布から `.flutter-sdk/` に入り、確かめの環境（通信なし）で `flutter --version` が動いた。YOH-123 の確かめはジョブが改めてする
