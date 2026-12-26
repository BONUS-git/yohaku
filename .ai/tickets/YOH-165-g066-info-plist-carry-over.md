# YOH-165 G-066 Flutter のプロジェクトを作るとき Info.plist の申告を残す
状態: open
M: M1
種類: 実装
担当: ジョブ
親: なし
依存: 前に要るもの: `roadmap.md` の表の、YOH-165 の行の「前に要るもの」が done

## 目的

YOH-105 が手で置いた `app/ios/Runner/Info.plist` の `ITSAppUsesNonExemptEncryption` = false を、`app/` に Flutter のプロジェクトを作る変更が壊さないようにする。

## 受け持つ TC

TC-104（申告。YOH-105 が作った点検をそのまま通す）。TC-043 は YOH-080 の作り直しが受け持つ（使う理由の文もそちらで足す）

## 範囲

- `app/` を作る変更（YOH-080 の作り直しの骨組み、または YOH-164 のあとの `flutter create`）は、既にある `Info.plist` を上書きしない。
  上書きされたときは、`ITSAppUsesNonExemptEncryption` = false を戻す
- `app/pubspec.lock` ができたら TC-104 の点検が暗号の部品の名前を確かめる（点検は変えない。落ちたら部品を外す）
- 変えないもの: `scripts/checks/tc104_export_compliance.py`・OQ-012（YOH-147）の答えで変わる値

## 受け入れ確認

- `app/ios/Runner/Info.plist` に `ITSAppUsesNonExemptEncryption` = false が残っている
- `sh scripts/check.sh` が通る（TC-104 を含む）
