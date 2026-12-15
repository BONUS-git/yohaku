# YOH-033 G-025 段 1 エントリ・月表示・手入力を実装する
状態: open
M: M1
種類: 実装

## 目的

`.ai/roadmap.md` の M1 の段 1（FR-001〜FR-008・FR-031〜FR-034）を実装し、`app/` を作る。`.ai/gaps.md` の G-025 の
(a)〜(c)（`environment.md` の §1・§2・§5 の準備と点検）と、G-024 の (a)（`security.md` の守りの自動の点検。ADR 0007・ADR 0008）を、
`app/` を作るこの段のうちに形にする。G-012 の境目のうち、今日と明日の境目（FR-005・FR-034）と月のサマリーの実績と予定の合計を
受け持つ。YOH-025 の子。

## 依存

- YOH-027（段 1 の TC）と YOH-029（G-024 の (a) の TC-042・TC-043）が done であること（どちらも done）
- `.ai/roadmap.md` の M1 の「着手の前に済ませるチケット」の表のチケットがすべて done であることと、
  表の下の (a)（画面を作る前に `design/notes.md` とモック `design/mock/a-paper-gray/` を読む）
- モック `design/mock/a-paper-gray/index.html`（月表示と月のサマリー。`.ai/features.md` の「画面との対応」）
- モック `design/mock/a-paper-gray/day.html`（日の詳細。段 1 はエントリの一覧と編集・削除・追加の部分）
- モック `design/mock/a-paper-gray/entry.html`（手入力）
- モック `design/mock/a-paper-gray/settings.html`（設定。段 1 は週の始まり（FR-032）の部分）
- `design/notes.md` の「守ること」「デザインの決まり」「配色」「文字」「余白」「レスポンシブの方針」
- 設計文書: `architecture.md`・`db.md`・`api.md`・`async.md`・`security.md`（「部品を足すときの確かめ方」と「権限」を含む）・
  `environment.md`・ADR 0001・ADR 0003・ADR 0004・ADR 0007・ADR 0008

## 受け持つ TC

TC-007・TC-008・TC-009・TC-010・TC-011・TC-012・TC-013・TC-014・TC-016・TC-017・TC-018・TC-019・TC-020・TC-021・TC-022・
TC-023・TC-024・TC-027・TC-030・TC-042・TC-043・TC-086（`.ai/tests/test-plan.md`）

## 範囲

- `app/` を作り、段 1 の FR を実装する（エントリの表・入力の確かめ・状態の判定・月表示・日の一覧・手入力・月のサマリー）
- G-025 の (a) `scripts/prepare.sh`、(b) `.gitignore` の追加、(c) `scripts/check.sh` に `flutter test --no-pub`・モデルの
  SHA-256 の照らし合わせ・署名の鍵と `key.properties` がないことの点検を足す。(d) は秘書の CI の側の作業で、`.github/` を変えない
- G-024 の (a): `scripts/check.sh` に、Android のリリース版のマージ済みのマニフェストと iOS の Info.plist・entitlements の点検と、
  アプリのデータのディレクトリに `NSURLIsExcludedFromBackupKey` を付けることの結合テストを足す。点検が崩れた入力で失敗することも
  テストで確かめる（TC-042・TC-043）。G-024 の (b) の両 OS の手の確かめは、カメラの取り込み（段 2）のあとで YOH-035 が受け持つ
- 依存を足すときは `scripts/prepare.sh` とマニフェストを更新する（ロックファイルは秘書が作る）
- 手入力の発生元を作るときの日付で分ける: 明日以後なら `one_off`（FR-018 の手入力の入口）、今日以前なら `manual`。
  作ったあとで日付を編集しても変えない（`api.md` の「手入力で保存する」。TC-016。段 4 の YOH-037 が TC-071 で確かめる）
- 空の月（エントリも定期項目の回も予定もない月。初めて開いた月を含む）の表示の既定 `[assumed]`（モックが見せないので
  `design/notes.md` の決まりに沿って描く）: 月表示の 7 列のマスはそのまま出し、マスに金額を出さない。月のサマリーは
  3 つの数字を「0 円」で出し、ほかの言葉（評価・促し）を足さない。月表示の下に、補助の文字（`#5e5a53`）で
  「撮って記録」と「手で入れる」で記録できることを 1 行だけ書く。権限は求めない（`notes.md` の「守ること」）。
  案内のための絵・ダイアログ・閉じる操作は出さない
- 段 1 の FR-006・FR-032・FR-033・FR-034 のうち、予定の表示（段 3。YOH-036）と定期項目の回（段 4。YOH-037）の部分は範囲の外

## 受け入れ確認

- 受け持つ TC のすべてが `sh scripts/check.sh` から自動で動いて通る
- 手入力の経路の守り（`security.md` の「経路ごとの断る条件と流量の上限」: 金額 1〜9,999,999,999 円・利用先 100 字・メモ 1,000 字）が
  TC-021・TC-022 で確かめられている
- `environment.md` の守り（Flutter SDK がなければ `check.sh` が黙って飛ばさず失敗する・モデルの SHA-256 が合わなければ失敗する・
  署名の鍵と `key.properties` がレポジトリにない）が `scripts/check.sh` で確かめられている（G-025 の (a)〜(c)）
- マニフェストと Info.plist の守り（ADR 0008・NFR-004・NFR-005・NFR-008）が TC-042・TC-043 で `scripts/check.sh` から自動で
  確かめられている: Android のリリース版のマージ済みのマニフェストの権限が `READ_CALENDAR` だけで、`android:allowBackup="false"` と
  cloud-backup と device-transfer をどちらも外す `dataExtractionRules` がある。iOS の Info.plist に `NSAppTransportSecurity` がなく、
  使う理由の文が `NSCameraUsageDescription`・`NSCalendarsFullAccessUsageDescription` だけで、entitlements に通信の項目がない。
  崩した偽のマニフェストと Info.plist では点検が失敗する
- アプリのデータのディレクトリを作るコードが `NSURLIsExcludedFromBackupKey` を付けることが、TC-043 の結合テストで確かめられている
  （ADR 0007・ADR 0008）
- `report.md` の「動作確認」に、流れの 1 と 6 を iOS と Android の両方でネットワークなしで通した記録と NFR-010 の計測の結果がある
- `sh scripts/check.sh` が通る
