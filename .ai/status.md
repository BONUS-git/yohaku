# 進捗（秘書が書く写し）

秘書の固定コードがマージのたびに書く（2026-12-15）。ジョブは変えない。コンソールは表示のたびに計算し直すので、この数と同じとは限らない（CI はあとで変わりうる）。

- 段階: 設計のレビュー
- 今の M: M1
- 点検 1 件
- 仕分け まだ

## 達成の事実
- [x] MVP（`.ai/mvp.md`）をマスターが確かめている
- [x] デザインのモック（`.ai/design/mock/`）をマスターが確かめている
- [x] `.ai/mvp.md` に中身がある
- [x] `.ai/brief-map.md` があり、ブリーフの見出しがすべて対応している
- [x] `.ai/adr/` に、決定の節（`## 決定`）で端末と部品の構成・主な技術の 3 つを決めた ADR が 1 つある（節に「端末」「部品」「技術」の語と中身がある）
- [x] `.ai/diagrams/` に Mermaid のユースケース図とコンポーネント図が別々にある
- [x] `.ai/roadmap.md` に今の M（M1）の FR の一覧がある
- [ ] 今の M（M1）の範囲の点検が 0 件
- [x] 設計のレビューを 1 往復した（2 回のレビュー）・最後のレビューの重大がすべて直してあるか（題に R-NNN の done のチケット）、`.ai/gaps.md` に持ち越してある
- [x] M1 の FR にかかわる図があり、どれも「確かめた M」が M1
- [ ] この段階の最新の仕分け（`.ai/triage.md`）があり、「今決める」が 0 件

## 暫定対応（`.ai/gaps.md` の暫定）
- G-003（M2）アプリ名・ブランドは未決定。M1 の間は仮の名前「余白」で進める
- G-005（M2）無料 / 有料の境界と料金。課金と広告は中心の体験（撮る → 予定とお金を月表示で見る）に要らないので M1 の外。M1 はすべて無料で、課金も広告も入れない。構想の方針は、日常の基本機能と CSV の書き出し（FR-036）は無料（`brief.md` 7）。M2 での検討項目: (a) 有料にする候補（クラウドバックアップ・端末間の同期・追加の便利機能。`brief.md` 7）の線引き（G-009 にかかわる）、(b) ストアの課金への対応（購入の復元、ネットワークなしでの購入の確認。NFR-002・NFR-004・NFR-007・NFR-016）、(c) 広告を入れるか（FR-008・NFR-007。広告の部品が通信することと NFR-004 が両立するか）、(d) 料金と公開の範囲、M1 の機能のうちどれを無料のままにするか（お金の判断なので M2 に入るときにマスターに聞く）。影響の範囲: `requirements.md`（「未決定事項」の料金の行・FR-008・FR-036・NFR-002・NFR-004・NFR-007・NFR-016）・`security.md`・`roadmap.md` の M2・G-009
- G-013（M2）YOH-006 には `M:`・`種類:` の行と題の G-NNN（G-005）がある。残るのは check.sh でチケットの 3・4 行目まで確かめること。YOH-007 には `種類:` の行がない（3 行目が `M: M1`。レビュー 0004）。3・4 行目を確かめる点検を入れる同じ変更で、YOH-007 に `種類:` の行を足す。`scripts/` は `.ai/` の外なので、次に触る M2 で入れる
- G-016（M2）OCR の精度の計測に実際の日本のレシートを使うか。M1 は作った画像で計測する（使う許可のある画像は足してよい） [assumed]（NFR-015・`tests/test-plan.md` の「OCR の精度の計測」・ADR 0005）。実際のレシートを集める方法・使う許可・公開レポジトリの外に置くかは、法と公開の範囲にかかるので M2 に入るときにマスターに聞く
- G-017（M2）OS とストアが集める統計（クラッシュの件数など、個人データを含まないもの）を見るか。M1 はクラッシュ報告と解析の部品を入れない（NFR-007）。見るなら、NFR-004・NFR-007 と両立するかと、公開の範囲を M2 で確かめる
- G-018（M2）ストアの開発者の登録（App Store と Google Play。費用がかかる）とアカウント。M1 に要るアカウントは 2 つに分ける（`architecture.md` の「費用とアカウント」）。実機で確かめる分は費用がかからない（iOS は Xcode と Apple ID の開発用の署名で自分の端末に入れる。Android は開発者モードと USB デバッグで入れ、署名の鍵は自分で作る）。公開できる形に署名する分（iOS の App Store・TestFlight 向けの署名、Google Play への提出）は登録が要る。M1 は登録せず、「最初の流れが両 OS の実機で通る」は登録なしで確かめ、「両 OS で公開できる状態」は登録のあとに残る手順が配布用の署名・提出・審査の申請だけの状態と読む [assumed]。その手順と登録の有無で変わる箇所は `deploy/readiness.md` に書く。この読み方なら M1 の完了を止めないので要回答にしない。登録するか・いつ・誰の名義かはお金と公開の範囲にかかるので、公開に進むときにマスターに聞く。Apple ID の用意と実機での確かめはマスターが行う。実際の ID などはレポジトリに書かない
- G-019（M2）`mvp.md` の範囲を変えない参照の直しが 2 つ残っている。(a) 「未確定」の表の「技術スタック・アプリ名・データ移行」の行から技術スタックを外す（ADR 0004・G-001 で決定。CF-007）。(b) 「M1 の完了の目安」の「両 OS で公開できる状態」の項に NFR-001 の番号を添える（CF-005）。どちらも範囲を変えない参照の直しで、`mvp.md` を直すと確認が外れるので、それだけで確認を外す変更として出さず、M1 の達成の確認のあと、次にマスターが `mvp.md` を確かめ直す変更とまとめて出す（YOH-031。`M: M2`。`roadmap.md` の M1 の「着手の前に済ませるチケット」の表の下の (b)。K-010）。直すまでの影響: `mvp.md` だけを読むと技術スタックが未決定と読めるが、正本は ADR 0004・`architecture.md`・`requirements.md` の「未決定事項」。NFR-001 の扱いは `roadmap.md` の M1 の受け入れ条件と CF-005 にある。どちらも範囲を変えないので M1 の実装を止めない。M1 の FR を指さない参照の直しで、あとで変えても安いので暫定。受け持つのは YOH-031（題に G-019）で、YOH-031 の変更で G-019 を「決定」にし、CF-005・CF-007 を解決済みにする
- G-020（M1）ONNX Runtime を Dart から呼ぶ方法と、PP-OCR の検出・認識の前処理と後処理は `environment.md` の §1 の「OCR の呼び方」に仮の既定として書いてある `[assumed]`。形にするのは段 2（OCR）の実装の YOH-034（題に G-020。受け持つ TC は `tests/test-plan.md` の TC-032〜TC-041 で、YOH-029 が書いた）。作ってから見直す。公式の ONNX Runtime Mobile の C API を `dart:ffi` で直に呼び（第三者の包みを使わない）、前処理と後処理は Dart で書いて端末なしで単体テストする。ADR 0004 は置き換えない（呼び方は差し替え口 `TextRecognizer` の内側に閉じ、あとで変えても安い）。危うさ（ffi の結び付けを保つ手間・Dart の処理が NFR-009 の時間を食うこと）の扱いは `open-questions.md` の RK-001
- G-024（M1）`security.md` の守りの確かめを、M1 の段に乗せる。`app/` がまだないので、今は点検できない。(a) 段 1（`app/` を作る）で `scripts/check.sh` に自動の点検を足す: Android のリリース版のマージ済みのマニフェストに `INTERNET`・`ACCESS_NETWORK_STATE`・`CAMERA`・`READ_MEDIA_IMAGES`・`READ_EXTERNAL_STORAGE`・`WRITE_CALENDAR`・`POST_NOTIFICATIONS` がなく、権限は `READ_CALENDAR` だけであること。`android:allowBackup="false"` と `dataExtractionRules`（cloud-backup と device-transfer をどちらも外す）があること。iOS の Info.plist に ATS の例外（`NSAppTransportSecurity`）と通信の entitlement がなく、使う理由の文は `NSCameraUsageDescription`・`NSCalendarsFullAccessUsageDescription` だけであること。アプリのデータのディレクトリを作るコードが `NSURLIsExcludedFromBackupKey` を付けること（ADR 0007・ADR 0008・NFR-004・NFR-005・NFR-008）。(b) 段 2（カメラ）で、カメラの権限を断ったときと OS の設定で取り消したときに、写真からの選択と手入力が使えることを両 OS の実機で手で確かめ、`report.md` の「動作確認」に記録する（NFR-006）。(a) は段 1 のうちに通すため段 1 の YOH-033（題に G-025）が受け持ち、その受け入れ確認と依存（ADR 0007・ADR 0008）に (a) の自動の点検（`tests/test-plan.md` の TC-042・TC-043）がある。(b) は YOH-035（題に G-024）が受け持ち、その受け入れ確認に両 OS の手の確かめ（TC-044・TC-045）がある。TC は YOH-029 が書いた `[assumed]`
- G-025（M1）`environment.md` の §1・§2・§5 の準備と点検を、`app/` を作る段 1 で形にする。`app/` がまだないので今は作れない。(a) `scripts/prepare.sh` を足す: `.flutter-version` の Flutter SDK を確かめ、`flutter pub get` で依存を取り、コミットした OCR のモデル（`app/assets/ocr/`）を `app/assets/ocr/models.sha256` と照らす（モデルは取らない）。(b) `.gitignore` に `key.properties`・keystore・ローカルの xcconfig・`.dart_tool/`・ビルドの出力を足す。(c) `scripts/check.sh` に足す: `app/` で `flutter test --no-pub` を動かす（Flutter SDK がなければ黙って飛ばさず失敗する）、コミットしたモデルの SHA-256 を照らす（ファイルがないか値が合わなければ失敗する）、署名の鍵と `key.properties` がレポジトリに入っていないことを確かめる。(d) 秘書の CI に `.flutter-version` の Flutter SDK を用意し、`check.sh` の前に `prepare.sh` を動かす（秘書の CI の側の作業で、ジョブは `.github/` を変えない）。段 1 のチケットは YOH-033（題に G-025）で、その受け入れ確認に (a)〜(c) がある。段 1 の TC は `tests/test-plan.md` の TC-007〜TC-014・TC-016〜TC-024・TC-027・TC-030（YOH-027）と、G-024 の (a) の TC-042・TC-043（YOH-029） `[assumed]`
