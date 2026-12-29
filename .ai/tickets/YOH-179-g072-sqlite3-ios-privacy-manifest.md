# YOH-179 G-072 同梱の SQLite の iOS の申告を見直す
状態: open
M: M1
種類: 検討
担当: ジョブ

## 目的

`sqlite3` の部品（3.9.4）には `PrivacyInfo.xcprivacy` がない。同梱の部品が理由の要る API を使っているかを、
ネットワークなしで調べ、`app/ios/Runner/PrivacyInfo.xcprivacy` の申告を直す要があるかを決める（TC-102・ADR 0018）。
審査の警告を実際に見る確かめは、アカウントと外部のサービスが要るので、マスターの確認のチケット（YOH-181）に分ける。

## 依存

- 前に要るもの: なし（部品の中身と Apple の理由の要る API の一覧を照らすだけ）

## 範囲

- 同梱の部品の中身が、理由の要る API（ファイルのタイムスタンプ・ディスクの空き容量など）を使っているかを、Apple の一覧と照らして調べ、結果を ADR 0018 か TC-102 の行に記録する
- 要るときは `PrivacyInfo.xcprivacy` と TC-102 の行を直す。要らないときは、理由を ADR 0018 に書く
- `scripts/checks/tc102_privacy_manifest.py` は変えない
- 審査の警告の確かめは YOH-181（`担当: マスター`）が持つ。ここではしない
- `.ai/gaps.md` の G-072 の理由を今の状態に書き直す
- 変えないもの: `.ai/mvp.md`・`.ai/roadmap.md`・`.ai/status.md`・`standards/`・`.github/`

## 受け入れ確認

- 部品の中身を調べた結果と、申告が要るかどうかの判断が、ADR 0018 か TC-102 の行に書かれている
- 要るときは申告が足されていて、TC-102 の点検が通る
- `sh scripts/check.sh` が通る
