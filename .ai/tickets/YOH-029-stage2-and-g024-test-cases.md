# YOH-029 G-029 段 2 の FR と G-024 の守りの TC をテスト項目書に書く
状態: done
M: M1
種類: 持ち越しの整理

## 目的

`.ai/triage.md` の仕分け 5 の K-008 と `.ai/gaps.md` の G-029 に対応する。`.ai/roadmap.md` の段の共通の受け入れ条件
（その段の FR の受け入れ確認の行がある）を段 2 について満たし、`security.md` の守りの確かめ（G-024 の (a)(b)）の TC を
書く。段 2 の実装（YOH-034）と G-024 の子（YOH-035）より先に切る（段の実装のチケットより先に TC のチケットを切る決まり）。G-024 の (a) の TC は段 1 の YOH-033 が受け持つ。

## 範囲

- `.ai/tests/test-plan.md` の「FR ごとの受け入れ確認」に、TC-032 から続き番号で次を足す
  - 段 2 の FR（FR-025〜FR-030・FR-037・FR-038）: TC-032〜TC-041。受け持つのは YOH-034
  - G-024 の (a) の自動の点検: TC-042（Android のマニフェスト）・TC-043（iOS の Info.plist・entitlements・
    `NSURLIsExcludedFromBackupKey`）。`app/` を作る段 1 のうちに通すため、受け持つのは YOH-033
  - G-024 の (b) のカメラの権限を断ったときと取り消したときの手の確かめ: TC-044（iOS）・TC-045（Android）。受け持つのは YOH-035
- 取り込みの経路の守り（`security.md` の「経路ごとの断る条件と流量の上限」の形式・枚数・長辺・金額・字数）を TC-033・TC-041 に入れる
- YOH-033・YOH-034・YOH-035 の「受け持つ TC」の欄に同じ番号を書く
- `.ai/gaps.md` の G-029 を「決定」にする
- 変えないもの: `brief.md`・`status.md`・`requirements.md`（FR を変えない）・TC-001〜TC-031 の確かめること

## 受け入れ確認

- `.ai/tests/test-plan.md` に FR-025〜FR-030・FR-037・FR-038 のそれぞれが少なくとも 1 つの TC の行に `FR-NNN` の形で書かれている
- 足した TC の番号は TC-032〜TC-045 で続き、どの行にも「自動」か「手」の別がある
- G-024 の (a) の自動の TC と、(b) の iOS と Android の手の TC がそれぞれある
- TC-032〜TC-041 の受け持つチケットが YOH-034、TC-042・TC-043 が YOH-033、TC-044・TC-045 が YOH-035 で、各チケットの
  「受け持つ TC」の欄と同じである
- `.ai/gaps.md` の G-029 の仕分けが「決定」である
- `sh scripts/check.sh` が通る
