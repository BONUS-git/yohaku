# YOH-105 G-048 暗号の輸出の申告の設定を置く
状態: done
M: M1
種類: 実装
担当: ジョブ

## 目的

`security.md` の「ストアの審査の申告」の決めどおり、iOS の `Info.plist` に `ITSAppUsesNonExemptEncryption` を false で置き、
暗号の部品を入れていないことを `scripts/check.sh` で確かめる。YOH-102 が決めた中身を作る実装のチケット。

## 依存

- 前に要るもの: `roadmap.md` の「準備書の審査の行を作るチケット」の表の、YOH-105 の行の「前に要るもの」が done
- 設計文書: `security.md` の「ストアの審査の申告」・「暗号化（ADR 0007）」・ADR 0007

## 受け持つ TC

TC-104（`.ai/tests/test-plan.md`）

## 範囲

- `app/ios/Runner/Info.plist` に `ITSAppUsesNonExemptEncryption` = false
- `scripts/check.sh` の点検: `Info.plist` の値が false であることと、`pubspec.lock` に暗号の部品（SQLCipher・OpenSSL・pointycastle
  など）がないことを確かめる。崩した偽物では失敗する（そのテストも足す）
- 点検は `scripts/checks/tc104_export_compliance.py`（`scripts/check.sh` が `scripts/checks/` を動かす）
- OQ-012（YOH-147）の答えで、このチケットが作るもののうち変わりうるのは、`Info.plist` の値と
  `scripts/checks/tc104_export_compliance.py` の期待の値（ほかは `gaps.md` の G-049・OQ-012 の一覧）
- この `Info.plist` は Flutter のプロジェクトができる前に手で置いた（`app/pubspec.yaml`・`app/pubspec.lock`・`project.pbxproj` はまだない。
  点検の `pubspec.lock` の半分は、lock も `pubspec.yaml` もないときは通る分岐で、今は `Info.plist` だけを確かめる）。
  `app/` を作る変更が `Info.plist` を残す作業は、`gaps.md` の G-066 の行と YOH-165（open）が受け持つ。
  TC-043 の使う理由の文は YOH-080 の作り直しが足す（このチケットでは足さない）
- Android にはアプリの中の宣言がないので、何も足さない
- 申告は `Info.plist` の値で済む。免除の読み（法の読み）が正しいかは、申請の前にマスターが確かめる（`gaps.md` の G-049）。
  ジョブはストアの操作も申請も行わない

## 受け入れ確認

- TC-104 が `sh scripts/check.sh` から自動で動いて通る
- `sh scripts/check.sh` が通る
