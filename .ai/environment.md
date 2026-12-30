# 開発・検証環境の構築計画

M1 を作って確かめる環境の計画。開発環境のスタック・検証環境・IaC の設計・しないこと・秘密の値と設定と、
マスターが用意するもの（最後の節。秘書が読み取ってマスターにチケットを出す）を書く。
前提は ADR 0004（Flutter と端末内の部品。サーバーを持たない）・ADR 0005（OCR の精度は作った画像を実機で計測する）・
ADR 0007（端末内のデータの暗号化は OS に任せる）・ADR 0008（OS のバックアップから外す）・ADR 0010（Flutter SDK は準備の台本がワークツリーの中に用意する）・ADR 0016（Flutter の設定と統計の置き場はワークツリーの中にする）・ADR 0011（バックアップの書き出しはパスワードを必須にする）と、`architecture.md`・
`security.md`・`tests/test-plan.md`。この文書は計画で、ここに書いた準備の台本と点検は段 1（`app/` を作る段）で形にする
（`gaps.md` の G-025）。

## §1 開発環境のスタック

ADR 0004 のとおり、iOS と Android のアプリを 1 つの Flutter（Dart）のコードから作り、サーバーを持たない（NFR-001・NFR-016）。

### SDK・言語・ビルドの道具

| 対象 | 使うもの | 要る場面 |
|---|---|---|
| 両 OS の共通 | Flutter SDK の stable の版（Dart を含む） `[assumed]` | すべて。`flutter test` は Flutter SDK だけで動く |
| iOS | macOS・Xcode・CocoaPods `[assumed]` | iOS のビルドと実機での確かめ |
| Android | Android SDK（コマンドラインの道具と platform）・JDK 17・Gradle（プロジェクトの Gradle wrapper） `[assumed]` | Android のビルドと実機での確かめ |
| OS に触れる薄い部分 | Swift（EventKit）・Kotlin（CalendarContract）。platform channel で呼ぶ（ADR 0004） | 予定の取得 `EventSource` |
| 保存 | SQLite・drift（コードの生成はなし。ADR 0017）。ホストのテストは OS の SQLite、端末は同梱の SQLite（ADR 0018） | 保存と移す処理（`db.md`） |
| OCR の計測の道具 | Python 3.9 以上（集計・点検は標準ライブラリだけ。画像を描き直すときだけ Pillow と Noto Sans JP）`[assumed]`（ADR 0009） | OCR の精度の計測の層 A（TC-002・TC-003・TC-090・TC-092）と画像の描き直し |

- 対応する OS の最低の版は iOS 17・Android 8.0（API 26） `[assumed]`。理由: iOS は `security.md` の「権限」のとおり、
  カレンダーの許可を iOS 17 以上のフルアクセス（`NSCalendarsFullAccessUsageDescription`）だけで求め、使う理由の文を
  これと `NSCameraUsageDescription` の 2 つに限る（`gaps.md` の G-024 の点検）。iOS 16 以下は別の使う理由の文と許可の形が
  要るので対象にしない。Android は ONNX Runtime Mobile と Flutter の stable が動き、OS の選択画面（Photo Picker の
  後方互換）とカレンダーの読み取りが使える範囲で、古い端末をなるべく残すため
- 開発機は macOS を既定にする `[assumed]`（iOS のビルドに Xcode が要るため）。端末なしのテスト（§2 の単体・結合）は
  Flutter SDK があれば Linux でも動く

### 版の固定の方針 `[assumed]`

- Flutter SDK の版は、`app/` の `.flutter-version`（版の文字列 1 行）で固定する。準備の台本と秘書の CI はこのファイルの版を使う
- Dart の部品は `pubspec.yaml` の範囲と、コミットする `pubspec.lock` で固定する
- iOS の部品は `Podfile.lock` を、Android は Gradle wrapper の版（`gradle-wrapper.properties`）と依存の版をコミットして固定する
- この文書には固定する版の数字を書かない。版の正本は上のファイルで、版を上げるときはそのファイルだけを変える（文書と版が食い違わないため）。
  「マスターが用意するもの」の表の「主版」は道具の版の大きな線（Flutter SDK の 3・JDK 17・Xcode 27・Python 3.9 以上）だけを、
  道具の版の数字で始めて書く。版を問わない道具には数字を書かない。対応する OS の最低の版は主版に書かず、§1 の対応する OS の最低の版の箇条書き（iOS 17・API 26）に置く
- 部品を足す・版を上げるときは、`security.md` の「部品を足すときの確かめ方」（RK-002）のとおり lock の差分と通信の有無を確かめる
- OCR のモデル（PP-OCR の検出と日本語の認識。ONNX）のファイルは `app/assets/ocr/` にコミットし、版と SHA-256 を
  `app/assets/ocr/models.sha256` に書く。準備の台本も `check.sh` もモデルを取らず、コミットしたファイルをこの値と照らすだけにする。
  `models.sha256` に行があるときだけ、ファイルがないか値が合わなければ失敗させる。行は、モデルを置く段 2 の YOH-034 が足す。
  それまでは行がなく、照らすものがないので、モデルがなくても `check.sh` は通る `[assumed]`（G-025）。モデルを替えるときは、ファイルと `models.sha256` を同じ変更で替える

### OCR の呼び方（G-020） `[assumed]`

- ONNX Runtime Mobile の公式の C API を、Dart の `dart:ffi` で直に呼ぶ。ネイティブのライブラリは公式の配布物
  （iOS は CocoaPods の pod、Android は Maven の AAR）から入れる。第三者の Dart の包み（パッケージ）は使わない
- 理由: 公式の配布物は両 OS で同じ C API を持ち、保守が ONNX Runtime の本体に付く。第三者の包みは保守が止まると版を
  上げられなくなる。呼ぶ関数はセッションを作る・入力を渡して推論する・出力を読むの数個で、包みなしでも量が小さい
- PP-OCR の前処理（縮小・正規化・テンソルへの詰め替え）と後処理（検出の確率の図から文字の枠を取る・認識の出力から
  文字列を取る CTC の復号）は Dart で書く。どちらも OS によらない純粋な処理なので、端末なしで単体テストできる（§2）
- 呼び方は差し替え口 `TextRecognizer` の実装（`api.md` の `platform/`）の内側に閉じる。替えても他の層に響かない
- 危うさ: ffi の結び付けを自分で保つ手間と、Dart の前処理・後処理が NFR-009 の時間を食うこと。扱いは
  `open-questions.md` の RK-001（区間の時間は TC-005 で測り、遅ければ前処理を isolate に移す・量子化したモデルに替える・
  iOS は Vision に差し替える）

## §2 検証環境

`tests/test-plan.md` の「自動」と「手」と「仮想端末」を、次の 4 つの確かめ方に当てる。「自動」は単体と結合で、`sh scripts/check.sh` から
ネットワークなしで動かす。「手」は端末での確かめで、確かめた日・OS・結果を `report.md` の「動作確認」に書く。「仮想端末」は同じ記録を書く。

| 確かめ方 | 対象 | 動かし方 | `tests/test-plan.md` の種類 |
|---|---|---|---|
| 単体 | 純粋な Dart の部品（エントリの決まり・状態の判定・回の計算・集計・レシートの読み取り・OCR の前処理と後処理・CSV・入力の確かめ・バックアップの形（見出し・区切り・ZIP・断る条件。偽物の `BackupCipher` を使う。TC-117〜TC-121）・DB を開くときの設定と削除のあとの片付け（TC-094・TC-095。テストの一時領域のファイルの SQLite を使う）） | `app/test/` の `flutter test`。端末も SDK の OS の部品も要らない。SQLite は OS のライブラリ（libsqlite3）を使い、ビルドのときに取りに行かない（ADR 0018） | 自動 |
| 結合 | 部品をつないだ操作（保存と移す処理・テンプレートを変える前の保存・取り込みの操作）。DB は開発機の OS の SQLite のメモリ上の DB（ADR 0018）、`EventSource` と `TextRecognizer` はテスト用の偽物に替える | `app/test/` の `flutter test` `[assumed]` | 自動 |
| 端末 | OS に触れる部分（カメラ・写真の選択・カレンダー・ONNX Runtime Mobile）と、時間（NFR-009・NFR-010）と、最初の流れ | 両 OS の実機を機内モードにして、`app/integration_test/` を `flutter test integration_test` で実機に向けて動かすか、人が手で操作する | 手 |
| 仮想端末 | Android の仮想端末（機内モード）で、OS の権限の画面と共有の画面を押す流れ（TC-053・TC-055・TC-079・TC-085。ADR 0015） | `e2e/` の Maestro の流れ。`sh scripts/e2e-build.sh android` が APK（`build/e2e/app.apk`）を作り、流れごとに仮想端末へ入れ直して流れを動かす（YOH-175）。`check.sh` は動かさず、形だけを点検する（TC-125・TC-126） | 仮想端末 |

### 準備と動かし方 `[assumed]`

- 依存の置き場: `prepare.sh` と `check.sh` は最初に `PUB_CACHE` をレポジトリの中の `.pub-cache/` に向ける。パスは実行時に
  求め、`.gitignore` に入れる。Flutter と Dart の依存はホームの下に書かない（ジョブの環境はワークツリーの中にしか書けない）。
  点検は TC-093（`scripts/test_prepare_pub_cache.sh`）
- Flutter SDK の用意: `app/.flutter-version` があるとき、`prepare.sh` は PATH の `flutter` を確かめる（見つからない・ファイルの権限
  （実行ビット・`bin/cache/` への書き込み）で動かない・出力がない・版が違う。原因を分けて書く）。ジョブの道具が生の `flutter` を断る
  のは台本が動く前で見えないので、ジョブは `flutter` を直接動かさず `sh scripts/prepare.sh`・`sh scripts/check.sh` を通して使う。どれかなら、その版の stable を公式の配布の一覧（`releases_<os>.json`）から選び、取って、
  SHA-256 を照らし、レポジトリの中の `.flutter-sdk/` に展開する（一時の場所も `.flutter-sdk/` の中。同じ版がすでにあれば取らない。
  取れない・一覧に版がない・値が合わない・展開できない・入れた SDK が使えないときは、理由を標準エラーに 1 行だけ書いて 1 で終わる）。
  入れた版は `.flutter-sdk/VERSION` に書く。一覧の URL は `YOHAKU_FLUTTER_RELEASES_URL` で替えられる（試験用。既定は公式の
  `releases_<os>.json`）`[assumed]`。以降の `prepare.sh` は `.flutter-sdk/flutter/bin` を PATH の先頭に置いて使い、`check.sh` は
  `.flutter-sdk/VERSION` が `.flutter-version` と同じときだけ同じ PATH の先頭に置く（決め方は `scripts/use_flutter_sdk.sh`）。
  SDK の点検で `flutter --version` が失敗したときは、その標準エラーの 1 行目を理由に入れる。`.gitignore` に入れ、
  ホームの下に書かない `[assumed]`（名前は `.flutter-sdk/`。用意の仕方は ADR 0010）。点検は TC-105（`scripts/test_prepare_flutter_sdk.sh`）。YOH-106 が作る
- Flutter・Dart の設定と利用の統計の置き場（G-025 の (a)・ADR 0016）: 引数なしの `prepare.sh` は、`ensure_flutter_sdk` の前に `HOME` と `XDG_CONFIG_HOME` を
  レポジトリの中の `.flutter-home/` に向け、`FLUTTER_SUPPRESS_ANALYTICS=true` にする（初めて動く Flutter・Dart が書く設定と統計の印を、ホームの下に書かせないため）。
  `check.sh` から動く `scripts/checks/flutter_test.sh` も同じ置き場を向ける。`.flutter-home/` は `.gitignore` に入れる。`pub get` のあとに
  `flutter precache --universal` を動かし、`flutter test --no-pub` がネットワークなしで動くようにする。点検は TC-131（`scripts/checks/tc131_prepare_flutter_home.sh`）
- ジョブの環境: ジョブの PATH に Homebrew の Flutter はない（OQ-008・YOH-164。動かなかった理由は ADR 0010 と G-044）。Flutter は `.flutter-sdk/` の SDK を使う。
  Xcode 27.3・CocoaPods 1.17.0・JDK 17.0.21.1・Android SDK のコマンドラインの道具 22.0（platform は android-36、
  build-tools は 36.0.0。`$ANDROID_HOME` は未設定）。ネットワークあり。書けるのはワークツリーの中だけ。引数なしの `prepare.sh` の再実行は
  ジョブの中で確かめられる（`app/pubspec.yaml` があるので `flutter pub get` と `flutter precache --universal` を動かして 0 で終わる）。ただし、ジョブの道具が
  `sh scripts/prepare.sh` を権限で断ることがある（YOH-080 の 2 回目・YOH-107。`retros.md`）。断られてもジョブは止めず、断られた命令に頼らない部分を進めて変更の説明に書き、秘書がワークツリーで `prepare.sh` を動かす（ADR 0010。DLG-22 は秘書の運用の決まり）。ジョブの PATH から Homebrew の Flutter を外すと決めた（OQ-008。決定。PATH の Homebrew の SDK はワークツリーの外の `bin/cache/` に書けず動かないため。G-044）。外すのはマスターの用意で、YOH-164（担当: マスター）が受け持つ。済んだことは YOH-164 と YOH-123 の確かめで見た。`.flutter-sdk/` がない新しいワークツリーでは、`prepare.sh` が PATH に flutter を見つけず、公式の配布から取って `.flutter-sdk/` に入れる（ADR 0010 の決定の 3）。
  `prepare.sh` をジョブで動かしてよいことは、マスターが決めた（`open-questions.md` の OQ-006。決定・ADR 0010）。
  2026-12-29 にジョブの中で確かめた（YOH-123。G-044）: (1) `prepare.sh` の前のジョブの PATH に flutter がなかった（`command -v flutter` は何も出さず、終了コード 1。`dart` も同じ）。
  (2) 確かめは `.flutter-sdk/` と `.pub-cache/` がないワークツリーから始めた。(3) ジョブの道具は `sh scripts/prepare.sh`・`.flutter-sdk/flutter/bin/flutter --version`・`sh scripts/check.sh` を断らなかった。断られた命令はない。
  (4) `sh scripts/prepare.sh` は `Flutter 3.50.1 を .flutter-sdk/ に入れた`（終了コード 0）。`.flutter-sdk/VERSION` は `3.50.1`。`app/.flutter-version`（YOH-123 が置いた）も `3.50.1`。
  (5) `.flutter-sdk/flutter/bin/flutter --version` は `Flutter 3.50.1 • channel stable`（Dart 3.14.0。終了コード 0）。
  (6) `prepare.sh` のあと、PATH を自分では変えずに `command -v flutter` を動かすと、`.flutter-sdk/flutter/bin/flutter`（ワークツリーの中。終了コード 0）が出て、Homebrew の道ではなかった。`prepare.sh` は子のプロセスなので呼んだ側の PATH は変えない。ジョブの PATH には、前もってワークツリーの `.flutter-sdk/flutter/bin` が入っている。そのため `prepare.sh` が SDK を入れたあとは、`command -v flutter` がこの道を返す。(1) で何も出なかったのは、PATH に Homebrew の道がないからではなく、その時点で `.flutter-sdk/` がまだなかったため。PATH に Homebrew の `bin` はない（入っているのは `sbin` だけ）。道の根拠は (5) が `.flutter-sdk/` の道を直接呼んで動いたことと、`scripts/use_flutter_sdk.sh` が `.flutter-sdk/VERSION`（`app/.flutter-version` と同じ `3.50.1`）の合うときだけ PATH の先頭に `.flutter-sdk/flutter/bin` を置くことの 2 つ。
  (7) `sh scripts/check.sh` は通った（`check: ok`。終了コード 0）。`check.sh` はその時点では flutter を呼ばなかった（`app/pubspec.yaml` がなかった）ので、使われた道は出力に出なかった。Homebrew の道を使わないことは、(5) が `.flutter-sdk/` の道を直接呼んで動いたことと、(6) で確かめた。
  2026-12-29 にジョブの中で確かめた（YOH-080。G-044）: `app/pubspec.yaml` ができたあと、(8) `sh scripts/prepare.sh` が `flutter pub get`（依存は SDK の `flutter` と `flutter_test` だけ）と
  `flutter precache --universal` を動かして終了コード 0 で終わった（`.pub-cache/` と `.flutter-home/` に書き、ホームの下には書かなかった）。
  (9) `flutter test --no-pub` が `scripts/checks/flutter_test.sh`（`check.sh` から動く）の中で通り、結果を `test-results/flutter-test.xml` に JUnit XML で書いた
  （テストは TC-043・TC-132 の名前のものだけ。skip と 0 件は失敗にする）。断られた命令はない。
- 仮想端末の流れの準備と実行（YOH-175・ADR 0015・ADR 0016）: `sh scripts/e2e-build.sh android [e2e/TC-NNN-<題>.yaml ...]`（流れを省くと `e2e/TC-*.yaml` のすべて）。
  手元でネットワークありで動かす台本で、`check.sh` は呼ばず、ジョブの中でも動かさない。`android` 以外の引数は使い方を出して 2 で終わり、前の確かめの失敗は標準エラーに
  `e2e-build: <理由>` を 1 行出して 1 で終わる。Android の SDK は環境変数 `ANDROID_HOME`（なければ `ANDROID_SDK_ROOT`）、JDK は `JAVA_HOME` で受け、書き込めない場所でもよい
  （SDK の中に書かない。Gradle には `android.builder.sdkDownload=false` を渡す）`[assumed]`。Flutter は `prepare.sh` が入れた `.flutter-sdk/` のものだけを使い（版は `app/.flutter-version`。
  PATH の flutter は探さない。なければ「先に `sh scripts/prepare.sh`」で止まる。同じ版の flutter が PATH にあると `prepare.sh` は `.flutter-sdk/` に入れないので（ADR 0010 の手順 2）、
  その場合は PATH から flutter を外して `sh scripts/prepare.sh` を動かす）、`flutter build apk --debug --target-platform android-arm64` を `HOME`・`XDG_CONFIG_HOME` を `.flutter-home/` に、`PUB_CACHE` を `.pub-cache/`、
  `GRADLE_USER_HOME`・`ANDROID_USER_HOME` を `build/e2e/` の下に向けたサブシェルの中で動かす。できた APK は `build/e2e/app.apk`（`build/` は `.gitignore` に入っている）で、arm64 だけを含むことを確かめる。
  入れる先は `emulator-*` で状態が `device` の仮想端末だけ（実機には入れない。`ANDROID_SERIAL` は候補にあるときだけ使い、省くと候補がちょうど 1 台のときだけ使う）。端末は API 36・arm64 で、`adb root` が使えること。
  流れ 1 つごとに、`adb uninstall` → `adb install`（権限は付けない）→ 偽のアカウント `yohaku-e2e`/`LOCAL` の「テスト用 カレンダー」と、今日 12:00〜13:00 の「テスト用 歓送会」を `content insert` で置き直す → `maestro test`。
  1 つでも流れが失敗すれば 1 で終わる。ネットワークを使うのはこの台本（と `prepare.sh`）だけ。点検は TC-126（`scripts/checks/e2e_build_test.sh`。偽の adb・flutter・maestro。ネットワークなし）
- 準備: `sh scripts/prepare.sh`。ネットワークありで、`app/pubspec.yaml` があれば `flutter pub get` を
  `.pub-cache/` で動かして依存を取る（`app/` は Flutter のアプリで pubspec が `sdk: flutter` に頼るので、単体の Dart SDK の
  `dart pub get` では取れない。dart だけあっても Flutter SDK がない扱い）。`app/pubspec.yaml` がないか、`app/.flutter-version` がなく `flutter` もなければ、
  分かる文を出して 0 で終わる（SDK がないことを確かめて止めるのは `check.sh` の側）。依存を入れるのはこの台本だけで、モデルは取らない。
  `app/assets/ocr/models.sha256` に行があるときだけ、OCR のモデルの SHA-256 を `scripts/checks/tc129_ocr_models.py` で照らし、合わなければ 1 で終わる（§1。TC-129）
- OCR の計測の画像を描き直すとき: `sh scripts/prepare.sh ocr-samples`。ネットワークありで、`python3` の確認、`.venv` への
  Pillow、`app/tool/ocr_samples/.fonts/` への Noto Sans JP（`samples.json` の SHA-256 と照らす）を用意する。`check.sh`（テスト）には要らない
- `check.sh` は `python3` で `app/tool/ocr_samples/run_tests.py` を動かし、結果を JUnit XML で `test-results/` に出す（`.gitignore` に入れる）。
  `python3` がなければ失敗する
- 確かめ: `sh scripts/check.sh`。同じ `PUB_CACHE`（`.pub-cache/`）と、版の合う `.flutter-sdk/` の SDK を使う。ネットワークなしで、文書の点検に加えて、`scripts/checks/` の確かめが `app/` で `flutter test --no-pub`（`flutter_test.sh`。結果は `test-results/flutter-test.xml`。
  依存が入っていないか SDK がなければ失敗する）・Android のリリース版のマニフェスト（TC-042）・iOS の Info.plist と entitlements（TC-043）・
  コミットした OCR のモデルの SHA-256（TC-129）・署名の鍵と `key.properties` がないこと（TC-130）を確かめる。モデルはレポジトリにあるので、準備をしていない手元や秘書の CI でも照らせる。
  ファイルがないか値が合わなければ失敗する。`check.sh` の命令は `scripts/checks/` のファイルをすべて動かす行で、確かめを足すときはそこにファイルを足すだけで済む
- `app/` があるのに Flutter SDK がないときは、`check.sh` を黙って飛ばさず失敗させる（確かめていないのに通ったと読ませないため）
- 秘書の CI は push のたびに `check.sh` を動かす。CI に Flutter SDK を用意するのは秘書の CI の側（`gaps.md` の G-025）
- 端末での確かめは開発機に両 OS の実機をつなぎ、マスターが行う（`architecture.md` の「費用とアカウント」）。
  Android の仮想端末は、画面の操作だけで確かめられる TC（`種類` が `仮想端末`）に使う（ADR 0015）。カメラの撮影・時間と OCR の計測・暗号化・OS のバックアップ・ストアの審査・表計算ソフトでの見え方の記録には、
  エミュレータとシミュレータを使わない（実機と結果が違いうるため。ADR 0005）。iOS のシミュレータは操作の下見だけに使う

### OCR の精度の計測の置き場所と回し方（ADR 0005）

やり方の細部は `tests/test-plan.md` の「OCR の精度の計測」。ここには置き場所と回し方だけを書く `[assumed]`。

| 層 | 置き場所 | 回し方 | いつ |
|---|---|---|---|
| 層 A の読み取り（自動・TC-001。G-039・YOH-088） | テストは `app/test/ocr/` | `check.sh` の `flutter test` に含める。OCR を通さず、サンプルの値から作った文字の行（`app/test_resources/ocr_layer_a/cases.json`。`layer_a.py` が作り、点検は TC-092・YOH-077）を読み取りに渡す | `check.sh` を動かすたび（CI では push のたび） |
| 層 A の集計と一覧と走らせ方（自動・TC-002・TC-003・TC-090・TC-092） | テストは `app/tool/ocr_samples/tests/`。サンプルの一覧は `app/tool/ocr_samples/samples.json`（ADR 0009） | `check.sh` の `python3` が `run_tests.py` を動かし（`layer_a.py` の点検・TC-092 も同じ `run_tests.py`）、JUnit XML を `test-results/ocr-samples.xml` に出す | `check.sh` を動かすたび（CI では push のたび） |
| 層 B（手・TC-004・TC-005。G-039。道具は YOH-079、実機の計測は YOH-151） | 計測は `app/integration_test/ocr_accuracy_test.dart`。画像は `app/test_resources/ocr/`（integration_test の資産として端末に入れる） | 両 OS の実機を機内モードにして `flutter test integration_test/ocr_accuracy_test.dart` を実機に向けて動かす。結果は画面とログに JSONL で出し、`app/tool/ocr_samples/metrics.py <samples.json> <結果の JSONL> --date --os --device --model --commit`（5 つとも必須）で「記録の形」の行にして、人が `report.md` に写す | M1 の動作確認のときと、モデル・前処理・読み取りの規則・サンプルのどれかを変えた変更の中 |
| 外のサンプルの集計（自動・TC-114。M2・FR-043） | 道具は `app/tool/ocr_samples/external.py`、テストは `app/tool/ocr_samples/tests/` | `check.sh` の `python3` が `run_tests.py` で動かす。偽の一覧と画像を一時ディレクトリに作って確かめ、本物のサンプルは使わない。本物を渡すのはマスターの任意で、JSONL を作る手順は G-062（`api.md` の「外のサンプルの道具」） | `check.sh` を動かすたび（CI では push のたび） |

- 画像を作る道具（`app/tool/ocr_samples/`）は開発機で動かし、描いた画像をコミットする。計測にネットワークもフォントの取得も要らない
- NFR-009 の時間: 集計（`app/tool/ocr_samples/timing.py`・TC-091）は `check.sh` の `python3` が `run_tests.py` で動かす（YOH-019）。
  実機の計測（TC-006）は、計測用のビルド（profile ビルドに `--dart-define=YOHAKU_MEASURE_NFR009=true`）が出す JSONL を
  `timing.py` で行にして `report.md` に写す。G-040 で行う（計測のビルドは YOH-074、実機の計測は YOH-152）

### バックアップの確かめの置き場所と回し方（M2・FR-044）`[assumed]`

| 層 | 置き場所 | 回し方 | いつ |
|---|---|---|---|
| 形・断る条件・置き換え・古い版（自動・TC-117〜TC-121） | テストは `app/test/backup/`。偽の値の入力は `app/test_resources/backup/`（版ごとの偽のバックアップ） | `check.sh` の `flutter test` に含める。偽物の `BackupCipher`・`BackupFilePicker`・`StorageInfo` と、テストの一時領域のファイルの SQLite・ディレクトリを使う。ネットワークなし。本物の暗号の API も端末も要らない | `check.sh` を動かすたび（CI では push のたび） |
| 本物の暗号と OS をまたぐ読み込み（手・TC-122） | `app/integration_test/backup_cipher_test.dart`（既知の値の確かめ。RFC 7914 などの PBKDF2-HMAC-SHA256 と、NIST の AES-GCM の試験用の値）と、人が行う手順 | 両 OS の実機を機内モードにして `flutter test integration_test/backup_cipher_test.dart` を動かし、iOS で書き出したファイルを Android で、Android で書き出したファイルを iOS で読み込む。結果は `report.md` の「動作確認」に書く | バックアップの暗号・ファイルの形・ファイルの選択を変えた変更の中と、M2 の動作確認のとき |

- 実際のパスワード・個人のデータは使わない。パスワードは偽の値（`yohaku-test-pw-1` など。NFC と NFD で字が変わる文字を含むものを 1 つ）、データはテスト用の偽の値にする
- `app/test_resources/backup/` の偽のバックアップは、確かめのたびに偽物の `BackupCipher` で作るか、偽の鍵で封じて置く。本物のパスワードで封じたファイルをコミットしない

## §3 IaC の設計

**M1 では IaC の対象なし。**

理由: `architecture.md` のとおり、M1 の構成要素は端末のアプリ 1 つだけで、サーバー・クラウドの DB・ホスティング・
ストレージ・定時の処理を持たない（NFR-002・NFR-004・NFR-016・ADR 0004）。データはすべて端末内の SQLite と画像のファイルに
置き、OCR のモデルはアプリに同梱する（RK-002）。M1 に要るのは実機の署名だけで、ストアの開発者の登録は公開に進むとき（`gaps.md` の G-018。M2）。
どちらもアカウントで、クラウドの資源ではない。秘書の CI は秘書の側のもので、このレポジトリの資源ではない。

M2 以降でクラウドの資源が要りうるのは、Google Calendar API との直接連携（G-007・M3。API の利用の設定と OAuth の
クライアント）・クラウドバックアップと端末間の同期（G-009・M3。保存先とその鍵。G-023）・OCR のクラウド補助（G-011・M3）。
どれも入れるかが決まっていないので、IaC の要否は `gaps.md` の G-026（M3）で検討する。

### OpenTofu を使う場合の構成（計画） `[assumed]`

クラウドの資源を持つと決めたときに、次の形で書く。いまは作らない。

- 置き場所: `infra/`。共通の部品は `infra/modules/`、環境ごとの入口は `infra/envs/dev/` と `infra/envs/prod/`
- 環境の分け方: dev（開発と確かめ）と prod（公開したアプリが使う）の 2 つ。環境ごとにクラウドのアカウント（か
  プロジェクト）を分け、dev の資格で prod を変えられないようにする
- state の置き場所: 環境ごとに別の遠隔の置き場所（オブジェクトストレージ）に置き、OpenTofu の state の暗号化を有効にし、
  ロックを使う。state をレポジトリにコミットしない（`*.tfstate` を `.gitignore` に入れる）
- 版の固定: OpenTofu の版と provider の版を固定し、`.terraform.lock.hcl` をコミットする
- 確かめ: `tofu fmt -check` と `tofu validate` を `check.sh` から動かす（ネットワークなしで動く範囲）。plan と apply は
  マスターが行う
- 値: 環境ごとの変数は `*.tfvars` に分け、秘密の値を入れない（§5）

## §4 しないこと

- IaC の適用（`tofu apply` など）・クラウドの契約・クラウドやストアのアカウントの作成・デプロイはしない
- ストアへの登録・配布用の署名・提出・審査の申請はしない（`architecture.md` の「費用とアカウント」・G-018）
- 費用のかかる操作はしない。この文書は計画で、必要になったら手順を文書に書き、行うのはマスター

## §5 秘密の値と設定

名前と置き場所の方針だけを書く。実際の値・パス・ID はこのレポジトリに書かない。

- アプリの実行時の秘密の値はない。通信しないので API の鍵もトークンも持たない（NFR-004・NFR-007）。`.env` の類も使わない
- 端末内のデータの暗号化の鍵をアプリは持たない。暗号化は OS に任せる（ADR 0007）。データは OS のバックアップから
  外す（ADR 0008）ので、OS のバックアップには鍵がない。書き出したバックアップの鍵は、毎回入れるパスワードから
  その場で作り、DB・設定・Keychain・Keystore のどこにも保存しない（ADR 0011・ADR 0014）。パスワードと鍵は `.env`・秘密の値の置き場にも、`app/test_resources/backup/` にも置かない
- アプリの設定（表示するカレンダー・OCR 後に画像を消すか）は秘密ではなく、端末内の SQLite の `settings` に置く（`db.md`）

開発と配布の秘密の値 `[assumed]`:

| 名前 | 中身 | 置き場所の方針 |
|---|---|---|
| Android の署名の鍵（keystore） | リリース版の署名の鍵 | 開発機のレポジトリの外。コミットしない |
| `key.properties` | keystore の場所・別名・パスワード | `app/android/` に置き、`.gitignore` に入れる |
| iOS のチームの ID | Xcode の署名のチーム | レポジトリの外の開発機の設定か、`.gitignore` に入れたローカルの xcconfig。プロジェクトのファイルに書かない |
| ストアのアカウントの資格 | App Store・Google Play | マスターが持つ。レポジトリにも CI にも置かない（G-018） |
| OpenTofu の state の暗号化の鍵（使う場合） | state の暗号化の鍵 | 環境変数で渡す。レポジトリと `*.tfvars` に書かない（§3） |

- M1 の秘書の CI は署名しないので、CI に秘密の値を置かない
- これらがレポジトリに入らないことは、段 1 で `.gitignore` と `check.sh` の点検にする（`gaps.md` の G-025・`security.md` の脅威の表）

## マスターが用意するもの

M1 を作って確かめるのに、ジョブ・CI・マスターの手元で用意が要るもの。種類と置く場所だけを書き、アカウントの ID・
プロファイル名・鍵の置き場所などの実際の値は書かない（§5）。ジョブの行は、ジョブの環境で確かめた値（2026-12-17）。
表の欄には決まった形の値だけを書き、補足は前置きと表の下に書く。`[assumed]` は CI の 2 行と Python の 2 行の値（主版・場所）と、libsqlite3-dev（CI）の場所と、Flutter SDK（CI）の主版 `3`。Flutter SDK（ジョブ）の主版 `3` は 2026-12-29 に `flutter --version` で確かめた（`app/.flutter-version` は 3.50.1）。
版の正本は、Flutter SDK が `app/.flutter-version`、CocoaPods が `app/ios/Podfile.lock`。Android SDK はコマンドラインの道具と platform と build-tools。
ジョブの PATH から Homebrew の Flutter を外し（OQ-008。決定。マスターが用意する。YOH-164（担当: マスター）。済んだことは YOH-164 と YOH-123 の確かめで見た。YOH-123 で確かめた（2026-12-29）: ジョブの PATH に flutter はなかった）、`prepare.sh` が `.flutter-sdk/` に版の SDK を用意する（G-044・YOH-106・ADR 0010）。CI の Flutter SDK の用意は G-046。
「CI」は秘書の CI（`gaps.md` の G-025 の (d)）、「ジョブ」は変更のジョブが動く環境。表の場所はジョブか CI だけ。
手元で用意するものは表の下の箇条書き（`gaps.md` の G-031）。
表の Flutter SDK（ジョブ）の行の確かめ方 `flutter --version` は、`prepare.sh` が用意した `.flutter-sdk/` の SDK で確かめる（PATH の flutter ではない。PATH に flutter がないことは表の下の箇条書きの項で確かめる）。
表の libsqlite3-dev（CI）の行は、`libsqlite3.so`（`sqlite3` が `dlopen` する版なしの名前）を置く開発用の部品。コマンドがないので確かめ方は `—` で、手で確かめるときは `python3 -c "import ctypes; ctypes.CDLL('libsqlite3.so')"` が成功すること（ADR 0018）。

| 道具 | 主版 | 場所 | 確かめ方 | 待つチケット |
|---|---|---|---|---|
| Flutter SDK | 3 | ジョブ | `flutter --version` | YOH-080 |
| Flutter SDK | 3 | CI | `flutter --version` | YOH-080 |
| Xcode | 27 | ジョブ | `xcodebuild -version` | YOH-080 |
| CocoaPods | 版を問わない | ジョブ | `pod --version` | YOH-080 |
| Android SDK | 版を問わない | ジョブ | `sdkmanager --version` | YOH-080 |
| JDK 17 | 17 | ジョブ | `java -version` | YOH-080 |
| Python 3 | 3.9 以上 | ジョブ | `python3 --version` | YOH-018 |
| Python 3 | 3.9 以上 | CI | `python3 --version` | YOH-018 |
| libsqlite3-dev | 版を問わない | CI | — | YOH-081 |

マスターの手元で用意するもの（実機をつなぐ macOS の開発機の側。§1・§2） `[assumed]`:

- iOS の実機: 主版は iOS 17 以上 `[assumed]`。確かめ方は `flutter devices` に出ること。待つもの: 段 1 の動作確認・YOH-151・YOH-152・YOH-159（バックアップを両 OS の間で読み込む。Android の実機も要る）
- Android の実機: 主版は Android 8.0（API 26）以上 `[assumed]`。確かめ方は `flutter devices` に出ること。待つもの: 段 1 の動作確認・YOH-151・YOH-152・YOH-159（同上。iOS の実機も要る）
- Android の仮想端末（Android Studio の AVD。API 36・arm64 の Google APIs の像。Play の像は使わない `[assumed]`）と Maestro（CLI）。台本に `ANDROID_HOME` と `JAVA_HOME` を渡す: 確かめ方は `adb devices` に仮想端末が出ることと `maestro --version`。待つもの: YOH-172・YOH-173・YOH-174（ADR 0015）
- Apple ID（費用のかからない開発用の署名。開発機の Xcode に入れる）: 主版は個人のアカウント `[assumed]`。確かめ方は iOS の実機に開発版を入れられること。待つもの: 段 1 の動作確認・YOH-151・YOH-152
- Android のリリース版の署名の鍵（自分で作る。置き場所は §5。公開の準備の確かめで、`deploy/readiness.md` の §1 の「署名」の行） `[assumed]`: 確かめ方は鍵が開発機のレポジトリの外にあること。待つもの: 段 5 の通しの確認
- OCR の計測の画像の描き直し（開発機でネットワークを使い、`sh scripts/prepare.sh ocr-samples` と `app/tool/ocr_samples/render.py` を動かす。手順は `app/tool/ocr_samples/README.md`） `[assumed]`: 確かめ方は `render.py` の出力のディレクトリ（60 枚の画像・`lines.json`・フォントのライセンスの表示）と `prepare.sh` が表示した sha256 を秘書に渡せていること（秘書の変更で 62 個のファイルが `app/test_resources/ocr/` に写され、`sh scripts/check.sh` の TC-003 の画像の点検が通る。`place.py` は渡す前の手元の点検に使う）。待つもの: YOH-114・YOH-124

- ジョブの PATH から Homebrew の Flutter を外す（OQ-008。ジョブの環境の側。ジョブが動く環境の設定で、マスターが行う） `[assumed]`: 確かめ方は `.flutter-sdk/` がないワークツリーで `command -v flutter` が何も出さないこと。受け持つチケット: YOH-164（担当: マスター）。待つもの: なし（YOH-123 で 2026-12-29 に確かめた）
- ストアの開発者の登録（App Store と Google Play。費用がかかる）は M1 では要らないので表に入れない。扱いは `gaps.md` の G-018（M2）
