# YOH-104 G-048 iOS のプライバシーマニフェストを置く
状態: done
M: M1
種類: 実装
担当: ジョブ

## 目的

`security.md` の「ストアの審査の申告」の決めどおり、`app/ios/Runner/PrivacyInfo.xcprivacy` を置き、その形を `scripts/check.sh` で
確かめる。YOH-102 が決めた中身を作る実装のチケット。マスターが Privacy Report を見る TC-103 は YOH-153。

## 依存

- 前に要るもの: `roadmap.md` の「準備書の審査の行を作るチケット」の表の、YOH-104 の行の「前に要るもの」が done
- 設計文書: `security.md` の「ストアの審査の申告」・「部品を足すときの確かめ方」
- 前に要るものは YOH-080 の done で、段 1〜段 4 の実装のチケットは待たない `[assumed]`（理由の要る API は今 0 件）
- 理由が要る API は、今のコード（`lib/`）がまだないので空。以降は `security.md` の「部品を足すときの確かめ方」の決まりで、使い始める変更が理由を足す

## 受け持つ TC

TC-102（`.ai/tests/test-plan.md`。TC-103 は子の YOH-153 が受け持つ）

## 範囲

ジョブが作るもの（TC-102）:

- `app/ios/Runner/PrivacyInfo.xcprivacy`: 追跡しない（`NSPrivacyTracking` が false）・追跡の宛先なし・集めるデータなし。
  理由が要る API は、アプリ自身のコードが使う種類だけを理由の符号付きで書く。部品の分は部品が持つマニフェストに任せる
- `project.pbxproj` がない今（G-064）は作らない。`PrivacyInfo.xcprivacy` を Runner の資源に入れる設定は YOH-165 が入れる（G-066）
- 点検 `scripts/checks/tc102_privacy_manifest.py`（`check.sh` が `scripts/checks/` を動かす）: `plistlib` で読み、上の形を確かめる。
  最上位のキーは 4 つだけ。崩した偽物では失敗する（自己テスト）。`project.pbxproj` の場合分け（`[assumed]`）:
  あれば Runner の資源に入っているかを確かめる・`app/pubspec.yaml` があって pbxproj がなければ落とす・両方なければ plist だけを確かめる

マスターが確かめるもの（TC-103。手）は YOH-153（`担当: マスター`）に分けた。ジョブはアーカイブを作らず、署名もしない

## 受け入れ確認

- TC-102 が `sh scripts/check.sh` から自動で動いて通る
- `project.pbxproj` も `app/pubspec.yaml` もない間、TC-102 は plist だけを確かめて通る（組み込みの残りは G-066 の行）
- `sh scripts/check.sh` が通る
