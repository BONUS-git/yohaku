# 進捗（秘書が書く写し）

秘書の固定コードがマージのたびに書く（2026-12-26）。ジョブは変えない。コンソールは表示のたびに計算し直すので、この数と同じとは限らない（CI はあとで変わりうる）。

- 段階: 実装
- 今の M: M2
- 点検 1 件
- チケット 23/38
- TC 2/13
- FR の TC 6/6
- gaps のチケットなし 3
- gaps の外待ち 3
- CI はコンソールで
- 今決める 0

## 達成の事実
- [x] MVP（`.ai/mvp.md`）をマスターが確かめている
- [x] デザインのモック（`.ai/design/mock/`）をマスターが確かめている
- [x] `.ai/roadmap.md` に今の M（M2）の FR の一覧があり、読めない範囲がない
- [ ] M2 のチケット（`M: M2`。実機の確認は動作確認の段階で）があり、すべて done
- [x] M2 の done のチケットの受け入れ確認に持ち越しの項目がない（持ち越すなら `.ai/gaps.md` の行にして、その G-NNN を書く）
- [x] M2 の FR にすべてテスト項目（`.ai/tests/test-plan.md` の TC）がある
- [ ] M2 の TC のテストがすべて通っている（skip と結果のないものは通っていない）
- [?] CI（GitHub Actions）が緑（マージの時点では未確定。コンソールで見る）
- [ ] M2 に向かう gaps の行（`[外待ち]` の行を除く）にすべてチケットがある
- [x] 地図（`.ai/INDEX.md`）に切れも漏れもない
- [ ] M2 の FR にかかわる図があり、その「確かめた M」が M2
- [ ] 準備書（`.ai/deploy/readiness.md`）の「確かめた M」が M2
- [ ] M2 の担当がマスターのチケットがすべて done
- [x] M2 の最新の仕分け（`.ai/triage.md`）があり、「今決める」が 0 件
- [x] 構想の要件すべてに向かう M がある（`.ai/allocation.md`）

## 実装済み（M2 のチケットで done）
- YOH-110 R-059 YOH-080 の前に要るものに OQ-006 がない
- YOH-111 R-060 YOH-107 と YOH-080 の前後が一方の向きでない
- YOH-112 R-061 マスターの作業を前提にするチケットの担当がマスターでない
- YOH-115 R-064 取り下げた YOH-078 が done のままで依存が解ける
- YOH-127 M2 の FR の一覧を roadmap に固定の書き方で置く
- YOH-128 M2 の FR のうちアプリを使わない TC（TC-113・TC-114）を作る
- YOH-129 G-003 アプリ名・ブランドをマスターに聞いて決める
- YOH-130 G-006 機種変更時のデータ移行の行を閉じる
- YOH-132 G-015 status.md の MVP の確認の写しを確かめて行を閉じる
- YOH-133 G-016 実際のレシートでの計測の扱いを閉じる
- YOH-134 G-017 OS とストアが集める統計を見るかを決める
- YOH-135 G-018 ストアの開発者の登録をマスターに聞いて決める
- YOH-136 G-021 アプリのロックと切り替え画面の覆いを決める
- YOH-137 G-022 OS のバックアップから外す決定を見直す
- YOH-138 G-034 ダークモードと文字の大きさの扱いを決める
- YOH-141 G-049 暗号の輸出の申告の読みをマスターに確かめる
- YOH-142 G-054 機種変更のファイルの読み込みを設計する
- YOH-143 G-056 開発のロードマップの要件の行を閉じる
- YOH-144 G-057 REQ-150 の仕様のそろえを確かめて行を閉じる
- YOH-148 G-059 REQ-055 の土日祝の扱いのそろえを確かめる
- YOH-149 G-060 なくなった PRE-065 を指す確かめと ADR の参照を直す
- YOH-150 G-058 retros に YOH-078 の 2 回目を足す
- YOH-155 G-061 M2 のアプリと公開の準備の TC を作る

## 未実装（M2 のチケットで done でない）
- YOH-031 G-019 mvp.md の範囲を変えない参照の直し 2 つ（open）
- YOH-126 R-067 M2 の FR がなく、範囲・TC・図が空（open）
- YOH-139 G-042 カメラの権限の理由をその場で示す TC を足す（open）
- YOH-140 G-043 DB の金額の上限の CHECK を確かめる TC を足す（open）
- YOH-145 G-003 アプリ名の答えに沿って行を閉じる（open）
- YOH-146 G-018 ストアの開発者の登録の答えに沿って行を閉じる（open）
- YOH-147 G-049 暗号の輸出の申告の答えに沿って行を閉じる（open）
- YOH-154 TC-110 両 OS を同じ日に公開して記録する（open）
- YOH-156 G-063 月表示の文字の大きさの widget テストを作る（open）
- YOH-157 FR-044 バックアップの書き出し（暗号・ファイルの形・TC-117・TC-121）を作る（open）
- YOH-158 FR-044 バックアップの読み込み（断る条件・置き換え・古い版・TC-118〜TC-120）を作る（open）
- YOH-159 TC-122 バックアップを両 OS の実機で書き出して読み込み、記録する（open）
- YOH-160 TC-109 公開の準備の点検を作る（open）
- YOH-161 TC-111・TC-115 土日祝で支払い日をずらさないテストを作る（open）
- YOH-162 TC-112 アプリ名の定数を作る（open）

## 暫定対応（`.ai/gaps.md` の暫定）
- G-003（M2）アプリ名・ブランドは未決定。M1 の間は仮の名前「余白」で進める。名前は 1 か所の定数から引く（FR-041・REQ-146）
- G-005（M2）無料 / 有料の境界と料金。課金と広告は中心の体験（撮る → 予定とお金を月表示で見る）に要らないので M1 の外。M1 はすべて無料で、課金も広告も入れない。構想の方針は、日常の基本機能と CSV の書き出し（FR-036）は無料（`brief.md` 7）。M2 での検討項目: (a) 有料にする候補（クラウドバックアップ・端末間の同期・追加の便利機能。`brief.md` 7）の線引き（G-009 にかかわる）、(b) ストアの課金への対応（購入の復元、ネットワークなしでの購入の確認。NFR-002・NFR-004・NFR-007・NFR-016）、(c) 広告を入れるか（FR-008・NFR-007。広告の部品が通信することと NFR-004 が両立するか）、(d) 料金の額と公開の範囲、M1 の機能のうちどれを無料のままにするか（お金の判断なので M2 に入るときにマスターに聞く。課金の形は買い切り・機種変更の移行は無料: G-054）。影響の範囲: `requirements.md`（「未決定事項」の料金の行・FR-008・FR-036・NFR-002・NFR-004・NFR-007・NFR-016）・`security.md`・`roadmap.md` の M2・G-009。残りはない（YOH-006 が done。秘書が閉じた）
- G-013（M2）YOH-006 には `M:`・`種類:` の行と題の G-NNN（G-005）がある。残るのは check.sh でチケットの 3・4 行目まで確かめること。YOH-007 には `種類:` の行がない（3 行目が `M: M1`。レビュー 0004）。3・4 行目を確かめる点検を入れる同じ変更で、YOH-007 に `種類:` の行を足す。`scripts/` は `.ai/` の外なので、次に触る M2 で入れる
- G-018（M2）ストアの開発者の登録（App Store と Google Play。費用がかかる）とアカウント。M1 に要るアカウントは 2 つに分ける（`architecture.md` の「費用とアカウント」）。実機で確かめる分は費用がかからない（iOS は Xcode と Apple ID の開発用の署名で自分の端末に入れる。Android は開発者モードと USB デバッグで入れ、署名の鍵は自分で作る）。公開できる形に署名する分（iOS の App Store・TestFlight 向けの署名、Google Play への提出）は登録が要る。M1 は登録せず、「最初の流れが両 OS の実機で通る」は登録なしで確かめ、「両 OS で公開できる状態」は登録のあとに残る手順が配布用の署名・提出・審査の申請だけの状態と読む [assumed]。その手順と登録の有無で変わる箇所は `deploy/readiness.md` に書く。この読み方なら M1 の完了は止めない（M1 は要回答にしない）。登録するか・時期・名義・テスターの集め方はお金と公開の範囲にかかるので OQ-011（要回答・M2 を止める）で聞いている。答えまで登録しない（PRE-093）。答えのあとのそろえは YOH-146。Apple ID の用意と実機での確かめはマスターが行う。実際の ID などはレポジトリに書かない
- G-019（M2）`mvp.md` の範囲を変えない参照の直し 2 つは YOH-031 で行う（`mvp.md` の直しは確認が外れるので、それだけの変更で出す）。(a) 「未確定」の表から技術スタックを外す（ADR 0004・G-001 で決定。CF-007）。(b) 「M1 の完了の目安」の「両 OS で公開できる状態」の項に NFR-001 の番号を添える（CF-005）。どちらも範囲（M1 に入れる FR・入れない FR・最初に通す一連の流れ・非機能要件）を変えない。それまでは ADR 0004 と `requirements.md` の「未決定事項」が正本
- G-020（M1）ONNX Runtime を Dart から呼ぶ方法と、PP-OCR の検出・認識の前処理と後処理は `environment.md` の §1 の「OCR の呼び方」に仮の既定として書いてある `[assumed]`。形にするのは段 2（OCR）の実装の YOH-034（題に G-020。受け持つ TC は `tests/test-plan.md` の TC-032〜TC-041 で、YOH-029 が書いた）。作ってから見直す。公式の ONNX Runtime Mobile の C API を `dart:ffi` で直に呼び（第三者の包みを使わない）、前処理と後処理は Dart で書いて端末なしで単体テストする。ADR 0004 は置き換えない（呼び方は差し替え口 `TextRecognizer` の内側に閉じ、あとで変えても安い）。危うさ（ffi の結び付けを保つ手間・Dart の処理が NFR-009 の時間を食うこと）の扱いは `open-questions.md` の RK-001
- G-024（M1）`security.md` の守りの確かめを、M1 の段に乗せる。`app/` がまだないので、今は点検できない。(a) 段 1（`app/` を作る）で `scripts/check.sh` に自動の点検を足す: Android のリリース版のマージ済みのマニフェストに `INTERNET`・`ACCESS_NETWORK_STATE`・`CAMERA`・`READ_MEDIA_IMAGES`・`READ_EXTERNAL_STORAGE`・`WRITE_CALENDAR`・`POST_NOTIFICATIONS` がなく、権限は `READ_CALENDAR` だけであること。`android:allowBackup="false"` と `dataExtractionRules`（cloud-backup と device-transfer をどちらも外す）があること。iOS の Info.plist に ATS の例外（`NSAppTransportSecurity`）と通信の entitlement がなく、使う理由の文は `NSCameraUsageDescription`・`NSCalendarsFullAccessUsageDescription` だけであること。アプリのデータのディレクトリを作るコードが `NSURLIsExcludedFromBackupKey` を付けること（ADR 0007・ADR 0008・NFR-004・NFR-005・NFR-008）。(b) 段 2（カメラ）で、カメラの権限を断ったときと OS の設定で取り消したときに、写真からの選択と手入力が使えることを両 OS の実機で手で確かめ、`report.md` の「動作確認」に記録する（NFR-006）。(a) は段 1 のうちに通すため段 1 の子の YOH-080（題に G-025）が受け持ち、その受け入れ確認と依存（ADR 0007・ADR 0008）に (a) の自動の点検（`tests/test-plan.md` の TC-042・TC-043）がある。(b) は YOH-035（題に G-024）が受け持ち、その受け入れ確認に両 OS の手の確かめ（TC-044・TC-045）がある。TC は YOH-029 が書いた `[assumed]`
- G-025（M1）`environment.md` の §1・§2・§5 の準備と点検を、`app/` を作る段 1 の最初の子（YOH-080）で形にする。`app/` がまだないので今は作れない。(a) `scripts/prepare.sh` の引数なしの準備に足す（`prepare.sh` は今、`PUB_CACHE` を `.pub-cache/` に向け、`app/pubspec.yaml` があれば `pub get` を動かす。SDK がなければ文を出して飛ばす（YOH-075）。OCR の画像の道具の `ocr-samples` の準備もある。以下は YOH-080 が足す残り）: `.flutter-version` の Flutter SDK を確かめ、コミットした OCR のモデル（`app/assets/ocr/`）を `app/assets/ocr/models.sha256` と照らす（モデルは取らない）。あわせて、`app/pubspec.yaml` ができて `pub get` を初めて動かすときに、Flutter や Dart がホームの下に書く設定・利用の統計（`.flutter`・`.dart-tool` など）の置き場を確かめ、止まるものは環境変数でレポジトリの中に向けて `.gitignore` と `environment.md` の §2 に書く `[assumed]`（YOH-075 は `app/pubspec.yaml` がなく Flutter を呼ばないので向けていない）。(b) `.gitignore` に `key.properties`・keystore・ローカルの xcconfig・`.dart_tool/`・ビルドの出力を足す。(c) `scripts/check.sh` に足す: `app/` で `flutter test --no-pub` を動かす（Flutter SDK がなければ黙って飛ばさず失敗する）、コミットしたモデルの SHA-256 を照らす（ファイルがないか値が合わなければ失敗する）、署名の鍵と `key.properties` がレポジトリに入っていないことを確かめる。(d) 秘書の CI に `.flutter-version` の Flutter SDK を用意し、`check.sh` の前に `prepare.sh` を動かす（秘書の CI の側の作業で、ジョブは `.github/` を変えない）。受け持つチケットは YOH-080（題に G-025。段 1 の YOH-033 の最初の子）で、その受け入れ確認に (a)〜(c) がある。YOH-080 の前に要るものは `roadmap.md` の「着手の前に済ませるチケット」の表がすべて done。モデルのファイルは YOH-034（FR-026）が置き、YOH-080 は行のない `models.sha256` とそれを照らす点検を作る `[assumed]`。段 1 の TC は `tests/test-plan.md` の TC-007〜TC-014・TC-016〜TC-024・TC-027・TC-030（YOH-027）と、G-024 の (a) の TC-042・TC-043（YOH-029）で、受け持つ子は `roadmap.md` の「段 1 の子チケット」の表 `[assumed]`
- G-039（M1）YOH-018 が作らないで残る OCR の計測の 3 つ。(a) 層 A は 2 つ。入力（`app/test_resources/ocr_layer_a/cases.json`）を作る道具 `layer_a.py` とその点検 TC-092 は YOH-077 で済んだ。TC-001（レシートの読み取りの層 A のテスト。`app/test/ocr/` の `flutter test`）は、`app/` と読み取り（FR-026）ができてから（YOH-088）。(b) 60 枚の画像・`lines.json`・フォントのライセンスの表示・`font.sha256` の固定は、Pillow と Noto Sans JP の取得にネットワークが要り、ジョブの中で作れない（描く道具と一覧と点検は YOH-018 で済んだ。描いて渡すのは YOH-114、置くのは YOH-124）。(c) は 2 つ。層 B の integration_test・動かす手順・`report.md` の「動作確認」の「OCR の精度」の小節の枠は、`app/` が要る（ジョブが作る。YOH-079）。TC-004・TC-005（両 OS の実機の計測と記録）は、実機が要るのでマスターの作業（YOH-151。`担当: マスター`）。親は YOH-073（題に G-039）で、(a) は YOH-077 と YOH-088、(b) は YOH-114 と YOH-124、(c) は YOH-079 と YOH-151 で作る。M1 の FR（FR-026・FR-028）と NFR-014・NFR-015 を指すので向かう M は M1。あとで変えても安いものではなく、段 2 の受け入れ条件の前に要る（`roadmap.md` の「段の受け入れ条件の計測を作るチケット」の表）
- G-040（M1）YOH-019 が作らないで残る NFR-009 の計測。YOH-019 は、時間のログの形・記録の形・集計の道具（`app/tool/ocr_samples/timing.py`）と TC-091 を作った。残りは (a) 計測用のビルド（profile ビルドに `--dart-define=YOHAKU_MEASURE_NFR009=true`）のタイマーとログ（`{"source", "ms"}` を 1 回ごとに 1 行。`app/` と写真の記録の流れ（FR-025・FR-029）ができてから）、動かす手順と `report.md` の「NFR-009 の時間」の小節の枠も、ジョブが作る（YOH-074。題に G-040）。(b) 両 OS の実機で、OS ごとにアプリを 1 回起動し、撮影 10 回・画像の選択 10 回を続けて測って 1 つの JSONL にし（起動をまたぐときは起動ごとに `timing.py` を動かす）、`timing.py` で行にして `report.md` の「動作確認」の「NFR-009 の時間」の小節に書く（TC-006）。実機が要るのでマスターの作業（YOH-152。題に G-040。`担当: マスター`）、(c) 3 秒を超えた OS があれば RK-001 の扱いを検討するチケットを秘書に頼んで切り、番号を記録の行に書く（YOH-152）。M1 の FR（FR-025・FR-029）と NFR-009 を指すので向かう M は M1。あとで変えても安いものではなく、段 2 の受け入れ条件の前に要る（`roadmap.md` の「段の受け入れ条件の計測を作るチケット」の表）
- G-044（M1）ジョブの環境の PATH から Homebrew の Flutter を外す（OQ-008 の決定。マスターの側の用意）。ジョブが作るもの（YOH-123）が残る。ジョブの環境（2026-12-17 に確かめた）で、Flutter SDK（3.50 stable）は入っているが `flutter` が動かない。ラッパーが動かすたびに SDK の `bin/cache/` に書こうとし、ジョブはワークツリーの中にしか書けないので止まる。YOH-080 は Flutter がなければ `check.sh` を失敗させるので、このままでは段 1 を始められない。暫定の扱い: YOH-106 が `scripts/prepare.sh` に、`app/.flutter-version` の版の Flutter SDK をワークツリーの中の `.flutter-sdk/` に用意させる（PATH の `flutter` が見つからない・権限で断られる・出力がない・版が違うときに、原因を分けて書いて入れ、以降はそれを使う）。`app/.flutter-version` は YOH-123 が置く（YOH-107 は取り下げ。閉じるのは YOH-123）。ジョブの環境の PATH には Homebrew の Flutter を置かない（OQ-008。決定。マスターの側で用意する。用意が済んだかは YOH-123 の最初の確かめで見る）。`.flutter-sdk/` がないワークツリーでは `prepare.sh` が `.flutter-sdk/` に入れる段に進む（台本と ADR 0010 は変えない）。YOH-106 と YOH-123 は YOH-080 の前に要る（`roadmap.md` の「着手の前に済ませるチケット」の表の行 17・18）。閉じ方: ジョブの中で `.flutter-sdk/` の SDK の `flutter --version` が動いたら、`environment.md` の表の版を確かめた値に直し、この行を「決定」にする。動かないときは YOH-123 を done にせず、原因をこの行に書く。2026-12-17 の YOH-080 の 2 回目では、ジョブの道具が `sh scripts/prepare.sh` 自体を権限で断り、変更が作られなかった（`retros.md`）。YOH-107 も同じ入り口を断られて変更が作られず、取り下げになった。原因はここに書く（権限で断られた。断られてもジョブは止めず、秘書がワークツリーで `prepare.sh` を動かす。ADR 0010）。ジョブで `prepare.sh` を許すか（SDK を取るネットワークと `bin/cache/` への書き込みを含む）は、許されている（OQ-006。決定）。YOH-123 で確かめるまで `flutter pub get` の再実行と `flutter test --no-pub` はジョブの中で確かめられない（`environment.md` §2）。そのあと YOH-080 で確かめる。Xcode 27・CocoaPods 1.17・JDK 17・Android SDK は確かめ済みで用意は要らない
- G-046（M1）`[外待ち]` レビュー 0011 の R-057（中）。秘書の CI に `.flutter-version` の Flutter SDK を用意し、`check.sh` の前に `prepare.sh` を動かす作業（G-025 の (d)）は、秘書の CI の側で、ジョブは `.github/` を変えない。今の CI に Flutter SDK がなく、YOH-080 が `check.sh` に `flutter test --no-pub` を足すと、CI は赤になる（Flutter がなければ黙って飛ばさず失敗する）。ジョブが作るものはなく、チケットは切らない。マスターか秘書が用意するもの: (a) CI のランナーに `.flutter-version` の版の Flutter SDK を入れる、(b) CI の手順で `check.sh` の前に `sh scripts/prepare.sh` を動かす。閉じ方: YOH-080 のあとの CI で `check.sh` が通ったら、`environment.md` の表の CI の行を確かめた値に直し、この行を「決定」にする。G-025 の行は変えない（既にある行の直しは承認を待つ）。M1 の達成の「CI が緑」はこの行が済むまで満たせない
- G-049（M2）暗号の輸出の申告（G-048 (c)）の読みの確かめ。`ITSAppUsesNonExemptEncryption` = false（OS の暗号だけを使い、M2 のバックアップの暗号化も OS の API で行い（ADR 0011）、通信もしないので免除の使い方）は輸出の規制の法の読みで、ジョブの `[assumed]`。読みは OQ-012（要回答。M2 を止める）で確かめる。答えが出るまで暫定の値のままにし、答えのあとに YOH-147 が文書をそろえる。影響の範囲: `Info.plist` の値・`security.md` の「ストアの審査の申告」・TC-104・ADR 0011 のバックアップの暗号化・`deploy/readiness.md` の申告の項目
- G-058（M2）R-065: YOH-078 の 2 回目（前に要る YOH-114 が open のまま出て取り下げ）の事実・原因・再発防止を `retros.md` の「YOH-078 の 2 回目」の節に書いた。再発防止は、秘書がジョブを出す前に roadmap の表の行の前に要るものがすべて done かを照らすこと。どの FR も M も指さないので、向かう M は MVP のあと（M2）。ジョブが作るものがあるので `[外待ち]` にしない。受け持つチケットは YOH-150
- G-060（M2）R-069 の残り: なくなった PRE-065 を指していた参照を、REQ-150 の前提の中身で指す形に直した。YOH-144 の受け入れ確認は「REQ-150 の前提に、書き出すたびのパスワード必須（OQ-009・ADR 0011）がある」を確かめ、ADR 0011 の背景は「`allocation.md` の REQ-150 の前提」を指す（YOH-149）。残りはない（YOH-149 が done。秘書が閉じた）
- G-061（M2）TC-109・TC-111・TC-112・TC-115 は `tests/test-plan.md` に行があり、受け持つチケットは YOH-155 の子の YOH-160（TC-109）・YOH-161（TC-111・TC-115）・YOH-162（TC-112）（YOH-155 で済んだ）。手の TC-110 は YOH-154、TC-113・TC-114 は YOH-128 が作った。残り: TC-111・TC-112・TC-115 のテストはアプリのコード（`app/` の Flutter のプロジェクト。段 1〜段 4 の実装のチケット）を待ち、TC-109 の点検は `deploy/readiness.md` の行がそろう M1 の達成を待つ。要件の漏れ: REQ-023。`allocation.md` の REQ-023 の受け入れ条件「`アカウント` でない項目がすべて済み」には、`公開` の行（TC-110 の結果。YOH-154 は TC-109 が通ることを前に要るので輪になる）と、マスターの作業の `署名`・`審査` の行も入り、仕様の「署名・提出・審査の申請だけが残る状態」と合わない。秘書が REQ-023 の受け入れ条件を、点検の対象にする種類（`アカウント`・`公開`・`署名`・`審査` を除く）にそろえる（これは秘書の作業として残る）。YOH-160 はその見直しが済んでから着手する
- G-063（M2）端末の文字の大きさの扱い: アプリは OS の倍率に従い、月表示のマスの中の字（日付の数字と 10px の金額）だけ倍率の上限を 1.0 にする `[assumed]`（`design/notes.md` の「文字」）。残り: widget テスト（TC-116）は、`app/` の月表示（YOH-082）と `flutter test --no-pub` を動かす行（YOH-080）を待つ。受け持つチケットは YOH-156
