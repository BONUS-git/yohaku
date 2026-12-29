# API 設計方針（層の境目と差し替え口）

M1 と M2 のアプリの中の層の分け方と、OS に触れる部品を隠す差し替え口。前提は ADR 0004（端末内の Flutter の構成）・
NFR-012（予定の取得を差し替えられる作り）と、`db.md` の表・`async.md` の操作の中で動く処理。取り込む・確認カードを保存する・
月を出すの操作と差し替え口の呼ぶ順の図は `diagrams/capture-sequence.md`。

## 受け持つ FR

- FR-017 — 定期項目の登録画面で、カードの引き落としを登録しないよう短く案内する（操作の一覧）
- FR-018 — 手入力の日付が明日以後なら、単発の予定として `source = 'one_off'` で作る。予定に金額を付けたエントリも `one_off`（日付は問わない）。行の形は `db.md` の「表」（操作の一覧）
- FR-021 — 端末の標準カレンダーの予定を `EventSource` で読み取る（差し替え口）
- FR-022 — 表示するカレンダーを選び、`settings` に保存する（操作の一覧）
- FR-023 — 予定の作成は `EventSource.openCreateScreen` で OS 標準の画面を開く（差し替え口）
- FR-024 — `EventSource` は書き込みのメソッドを持たない（差し替え口）
- FR-025 — 撮る・写真から複数枚を選ぶ・スクリーンショットを選ぶ取り込みの操作（操作の一覧）
- FR-026 — `TextRecognizer` が文字の行を取り、ドメインの関数が合計金額・日付・店名だけを取り出す（差し替え口・ドメインの関数）
- FR-027 — 日本語のレシートに合わせた抽出の決まりをドメインの関数に持つ（ドメインの関数）
- FR-028 — 取れなかった項目は空のまま確認カードに渡す（ドメインの関数）
- FR-029 — 確認カードの保存を 1 操作 1 トランザクションで行う（操作の一覧）
- FR-031 — 手入力の操作（必須は金額だけ、日付と種別の初期値）（操作の一覧）
- FR-032 — 月表示の操作（日ごとの合計・予定の有無・週の始まり）（操作の一覧）
- FR-033 — 日の詳細の操作（予定とエントリの一覧、回の修正・スキップ、追加）（操作の一覧）
- FR-034 — 月のサマリーの集計（ドメインの関数・操作の一覧）
- FR-035 — 定期項目の一覧・追加・編集・終了・削除・履歴の操作（操作の一覧）
- FR-036 — 7 列の CSV を作り、OS の共有の画面に渡す（操作の一覧の CSV）
## API・DB・バッチの責務の分け方

- **外に出す API はない。** サーバーを持たず、アプリは通信しない（NFR-004・NFR-016・`architecture.md`）。
  この文書の「API」は、アプリの中の層の境目（Dart の呼び出し）を指す
- **DB** は、保存の差し替え口（下の `EntryRepository` など）の裏にある drift だけが触る。表とライフサイクルは `db.md`
- **バッチはない。** 定時の処理と夜間のバッチを持たず（`async.md` の「行わない処理」・G-027）、操作の中で動く処理と
  その冪等性は `async.md` の処理ごとの節

## 層

`app/lib/` を次のディレクトリに分ける `[assumed]`。

| 層 | ディレクトリ | 中身 | 呼んでよいもの |
|---|---|---|---|
| 画面 | `ui/` | Flutter のウィジェットと画面の状態 | 操作だけ |
| 操作 | `usecase/` | 1 つのユーザーの操作を 1 つのメソッドにしたもの | ドメイン・差し替え口 |
| ドメイン | `domain/` | 純粋な Dart の型と関数。I/O をしない | ドメインだけ |
| 保存 | `data/` | drift の表と、保存の差し替え口の実装 | drift |
| OS の部品 | `platform/` | `EventSource`・`TextRecognizer` などの実装（platform channel・ONNX Runtime） | OS と部品 |

- 画面 → 操作 → ドメイン・差し替え口、の向きにだけ呼ぶ。画面は drift や platform channel を直接呼ばない
- ドメインは I/O をしない（今日の日付も引数で受け取る）。端末なしで `flutter test` で確かめる（RK-007）
- 保存を伴う操作は 1 操作 1 トランザクション（`db.md`）。トランザクションは操作の層が保存の差し替え口の
  `transaction` で囲む `[assumed]`。例外は 2 つで、画像の参照を入れる `setImagePath` と、紐づけの日付を直す
  `fixLinkDate`（月を出すの ⑥）。どちらも確定のあとの別の 1 文・別のトランザクションで、操作の `transaction` では
  囲まない（下の「画像の書き込みの順とトランザクション」・`async.md` の ③・⑥）
- 権限は、それを使う操作が最初に要るときに理由を示して求める（NFR-005）。断られても、その権限を使わない操作は動く（NFR-006）。
  権限ごとの求める時と断られたときの動きは `security.md` の「権限」

## 差し替え口

OS や外の部品に触れるものは Dart の抽象クラスにし、操作は抽象クラスだけを使う。実装は起動時に 1 か所で渡す `[assumed]`。

### `EventSource`（予定の取得。NFR-012）

| メソッド | 引数 | 結果 | FR |
|---|---|---|---|
| `listCalendars` | なし | カレンダーの一覧（識別子・名前・色）／権限なし／使えない。権限をまだ求めていなければ、OS の確認の画面で求める | FR-021・FR-022 |
| `eventsIn` | カレンダーの識別子の集合（`visible_calendars` が未設定なら「すべて」）・期間（開始日・終了日） | 予定の一覧（`event_id`・`external_id`・`calendar_id`・題・開始・終了・終日・繰り返しか）／権限なし／使えない。権限を求めず、まだ求めていない・断られた・取り消されたときは「権限なし」 | FR-021 |
| `openCreateScreen` | 初期の日付 | OS 標準の作成画面を開く。作られた予定は次の読み取りで出る | FR-023 |

- **書き込みのメソッドを持たない**（FR-024）。予定の作成・編集は OS 標準の画面に任せる
- 権限を求めるのは `listCalendars` だけで、呼ぶのは「カレンダーを選ぶ」と「予定に金額を付ける」の操作だけ（`security.md` の
  「権限」）。月を出す・日を出す操作は `eventsIn` だけを呼ぶので、起動して月表示を出しても権限を求めない（`mvp.md` の
  流れの 1） `[assumed]`
- 結果は「予定の一覧」「権限なし」「使えない」のどれかの型で返し、例外で操作を止めない。権限なし・使えないときは、
  月表示は予定なしで続ける（NFR-006）
- 実装は iOS は EventKit、Android は CalendarContract（ADR 0004）。Google Calendar API の直接連携に替えるときは、
  この差し替え口の実装を足すだけで、操作と画面は変わらない（`gaps.md` の G-007）

### `TextRecognizer`（文字の認識）

| メソッド | 引数 | 結果 | FR |
|---|---|---|---|
| `recognize` | 画像のパス | 文字の行の一覧（文字列・位置の矩形・確からしさ）／失敗 | FR-026 |

- 長辺を 4,000px 以下に縮める処理は、純粋な関数 `fitLongSide(幅, 高さ, 上限 = 4,000)`（結果は縮めたあとの幅・高さ。
  長辺が上限以下ならそのまま、超えるなら縦横比を保って長辺を上限にする）として `platform/` に置く `[assumed]`。
  本物の `TextRecognizer`（PP-OCR・Vision）の `recognize` がこの関数で大きさを決め、読み込んだ画像の写しをメモリ上で
  縮めて認識する。`ImageStore` の画像は縮めない。理由: 縮めるのは OCR の負荷を抑えるためだけで、画素を扱う部分と
  大きさの決め方を分ければ、端末なしで単体で確かめられるため。偽物の `TextRecognizer` は縮めない。本物の `recognize` が
  この関数を呼ぶことは、部品の TC か NFR-009 の計測で確かめる。形式の外・壊れた画像は `recognize` が「失敗」を返す
- 実装は同梱した PP-OCR を ONNX Runtime Mobile で動かすもの（ADR 0004）。iOS の Vision に替えられる
- 端末内だけで処理し、通信しない（NFR-004）。時間は NFR-009 で測る

### そのほかの差し替え口

| 差し替え口 | 責務 | 主なメソッド |
|---|---|---|
| `ImagePicker` | カメラで撮る・写真から複数枚を選ぶ（OS の選択画面を使い、写真の権限を求めない。`security.md` の「権限」）。`pickImages` は上限の枚数（30）を引数で受け、それを超える枚数を選ばせない `[assumed]`。結果は例外にせず型で返す（下の箇条）。`takePhoto` は 撮れた画像／権限なし（カメラの権限を断られた・取り消された）／取りやめ／使えない、`pickImages` は 選んだ画像／取りやめ／使えない `[assumed]` | `takePhoto`・`pickImages` |
| `ImageStore` | 画像をアプリの保存領域の `images/pending/`・`images/` に置く・移す・消す（`db.md` の「画像」）。パスはアプリが作り（UUID）、`images/` の外を指すパスを断る。DB には触れない。`commit` は `images/` からの相対パスを返す。`sweep` は「エントリが指すパスの集合」を受け取り、`images/pending/` を空にし、`images/` のうちその集合にないファイルと選択の部品のキャッシュの写しを消す（`async.md` の ④） | `putPending`・`commit`・`delete`・`sweep` |
| `Clock` | 端末のローカルの今日（`app/lib/domain/clock.dart`。実装は `app/lib/platform/system_clock.dart` の `SystemClock`） | `today` |
| `ShareTarget` | ファイルを OS の共有の画面に渡す | `shareFile` |
| `BackupCipher`・`BackupFilePicker`・`StorageInfo`・`BackupRepository` | バックアップの暗号・ファイルの選択・空きの確かめ・4 つの表の読み出しと置き換え（FR-044。下の「バックアップの差し替え口（FR-044）」） | 下の節 |
| `EntryRepository` | `entries`・`event_links` の読み書き（`app/lib/domain/entry_repository.dart`。drift の実装は `app/lib/data/drift_entry_repository.dart`）。今あるのは `transaction`・`save`・`onDay`・`inMonth`（その月の行を日付・id の順に。`WHERE date >= ? AND date <= ?` で値は `Variable`）・`update`（`EntryChange` の直せる 5 項目だけを UPDATE 1 文で直し、直した行があれば true。発生元・画像・定期の列は変えない）・`delete`・`checkpointWal`（`PRAGMA wal_checkpoint(TRUNCATE)`。トランザクションの外で呼ぶ）だけで、残りは使うチケットが足す。`save`・`update` は `''` の利用先・メモを NULL にし、`created_at`・`updated_at` を UTC で入れる | `transaction`・`inMonth`・`onDay`・`save`・`update`・`saveOccurrences`（INSERT OR IGNORE）・`setImagePath`・`imagePaths`・`fixLinkDate`・`delete`・`checkpointWal`・`allForExport` |
| `RecurringRepository` | `recurring_items` の読み書き | `all`・`save`・`update`・`delete` |
| `SettingsRepository` | `settings` の読み書き（`app/lib/domain/settings_repository.dart`。drift の実装は `app/lib/data/drift_settings_repository.dart`）。`get` は行がなければ null、`set` は `INSERT … ON CONFLICT(key) DO UPDATE` 1 文で、値は `Variable`。書く前に `checkSetting` を通し、`db.md` の 3 つの鍵以外と、決まりの外の値（`week_start` が `sunday`・`monday` 以外、`delete_image_after_ocr` が `0`・`1` 以外）は `ArgumentError`（文に値を入れない）`[assumed]` | `get`・`set` |

- `ImagePicker.takePhoto` が「権限なし」を返したときは、取り込みを始めず、`security.md` の「権限」のとおり設定画面へのボタンを示し、
  写真からの選択と手入力は使える（NFR-006）。繰り返し権限を求めない。Android は intent で OS のカメラを開くので
  「権限なし」にならず、カメラのアプリが使えない・撮らずに閉じたときは「使えない」「取りやめ」になる（TC-045）
- `EntryRepository.setImagePath(entry_id, image_path)` は `entries.image_path` を入れる UPDATE の 1 文
- `EntryRepository.imagePaths` は、どのエントリも指している `image_path` の集合を読む（読むだけ）
- `EntryRepository.fixLinkDate(link_id, 開始)` は、予定の開始が動いた紐づけのエントリの `date` と `instance_start` を直す（`async.md` の ⑥）

偽物（テスト用の実装）を差し替え口ごとに作り、操作を端末なしで確かめる（RK-007）。

### バックアップの差し替え口（FR-044）

M2 で足す。ファイルの形は `db.md` の「バックアップのファイル」と ADR 0014。結果は例外にせず型で返す。

| 差し替え口 | メソッド | 引数 | 結果 |
|---|---|---|---|
| `BackupCipher` | `randomBytes` | 長さ | OS の乱数（塩と nonce の頭に使う） |
| | `openKey` | パスワード・塩・反復の回数 | 鍵の控え（OS の側が持つ鍵を指す不透明な番号）／失敗。パスワードを NFC に正規化し、PBKDF2-HMAC-SHA256 で 32 バイトの鍵を導く |
| | `seal` | 鍵の控え・nonce（12 バイト）・AAD・平文 | 暗号文 ‖ タグ（16 バイト） |
| | `open` | 鍵の控え・nonce・AAD・暗号文 ‖ タグ | 平文／開けない（タグが合わない） |
| | `close` | 鍵の控え | 鍵を消す |
| `BackupFilePicker` | `pick` | 写し先のディレクトリ（`restore/`） | 写したファイル（パス・大きさ）／取りやめ／使えない／書けない（空き不足を含む）。OS のファイル選択の画面で選ばせ、権限は求めない。種類を絞らず、中身の見出しで確かめる |
| `StorageInfo` | `freeBytes` | パス | そのボリュームの空きのバイト数／読めない（読めなければ断る側に倒す） |
| `BackupRepository` | `readAll` | なし | 1 つの読み取りのトランザクションで読んだ 4 つの表の全行 |
| | `stage` | 一時の SQLite のパス・`schemaVersion`・表ごとの JSON の行 | 版ごとの形（`app/drift_schemas/`）の一時の SQLite に入れ、今の版へ移したあとの件数と金額の合計／行の拒否（入力の確かめか CHECK に通らない） |
| | `replaceAll` | 一時の SQLite のパス | 1 つのトランザクションで、今の 4 つの表をすべて消し、一時の SQLite の行を入れる。失敗したら戻る。確定のあとに `wal_checkpoint(TRUNCATE)` |

- `BackupCipher` の鍵は OS の側だけにあり、Dart に返さない。操作は、使い終わったら（断る・失敗・成功のどれでも）`close` を呼ぶ。パスワードは `openKey` の引数として渡すだけで、操作は保存しない
- 実装は iOS が CryptoKit の `AES.GCM` と CommonCrypto の `CCKeyDerivationPBKDF`、Android が `javax.crypto` の `Cipher` と `Mac`（ADR 0011・ADR 0014）。`pubspec` に暗号の部品を足さない（TC-104）
- `ImageStore` には、バックアップのために `read`（相対パスの画像をバイトの流れで読む。`images/` の外を指すパスは断る）と `replaceAll`（新しい画像のディレクトリを `images/` と入れ替え、前を消し、`images/pending/` を空にし、iOS は `NSURLIsExcludedFromBackupKey` を付け直す）を足す。`StorageInfo` は iOS の空きの API を使うので、`PrivacyInfo.xcprivacy` に理由 `E174.1` を書く（`security.md` の「ストアの審査の申告」）

### 画像の書き込みの順とトランザクション `[assumed]`

- `save` は `image_path` を入れずに確定する（1 操作 1 トランザクション）。確定のあとで、設定が「画像を残す」（0）なら
  `ImageStore.commit` で `images/` に移し、返った相対パスを `setImagePath` で入れる。`setImagePath` は 1 文だけの
  UPDATE で、その 1 文が 1 トランザクション。`transaction` では囲まない
- `commit` のあと・`setImagePath` の前に止まったときは、エントリの行は残り `image_path` は NULL のまま。どのエントリも
  指さない `images/` のファイルは次の取り込みの始めの ④ で消える。`save` は戻さない（`db.md` の「画像」）
- ④ の掃除は、操作が `imagePaths` でエントリが指すパスを読み、`ImageStore.sweep` に渡す。`ImageStore` は DB に触らない
- ⑥ の `fixLinkDate` は、月を出すの中で `eventsIn` の結果を受けてから、直す紐づけごとに 1 トランザクションで行う

## ドメインの関数

どれも純粋な Dart で、引数だけから結果を出す。

| 関数 | 中身 | FR |
|---|---|---|
| 状態の判定 | 日付と今日から実績か予定か（今日は実績。G-012） | FR-005・FR-006（`async.md`） |
| 回の計算 | 定期項目・期間・保存した回の日付から、求める回を出す（末日の扱い・起点・枠。ADR 0003）。土日祝の調整の引数を持たない（FR-040） | FR-010・FR-011・FR-016（`db.md`） |
| レシートの読み取り | 文字の行から、合計金額（「合計」などのキーワードの近くの金額）・日付（和暦・西暦・区切りの書式）・店名（上部の行）だけを取り出す。取れない項目は空 | FR-026・FR-027・FR-028 |
| 月の集計 | 日ごとの支出・収入、実績と予定の分け、月のサマリーの 3 つの値。`skipped = 1` は数えない（実装は `app/lib/domain/month_totals.dart` の `totalMonth`。月の 7 列のマスは `month_grid.dart` の `monthGrid`） | FR-032・FR-034・FR-016 |
| CSV の組み立て | 行から 7 列の CSV の文字列を作る | FR-036 |
| 入力の確かめ | 保存の前に、金額（1〜9,999,999,999 円の整数）・利用先（100 字まで）・メモ（1,000 字まで）・定期項目の名前（100 字まで）を確かめ、外れた欄と理由を返す。エントリと定期項目を保存する操作（手入力・確認カード・エントリの編集・回の修正・定期項目の追加と編集・予定に金額を付ける）はどれもこれを通し、外れたら保存しない。値は `security.md` の「経路ごとの断る条件と流量の上限」と同じ。字数は書記素（見た目の 1 文字）で数える `[assumed]`。金額の範囲は `db.md` の CHECK でも守る。実装は `app/lib/domain/entry_validation.dart` の `validateEntryInput`。金額は半角の数字だけを受ける `[assumed]`（空は「金額がない」、負の数・0 は「小さすぎる」、11 桁以上は桁あふれの前に「大きすぎる」、全角・小数・空白・符号つきの正の数は「整数でない」）。結果は外れた欄（`EntryField`）と理由（`InputProblem`）の一覧で、理由に入力の値を入れない | FR-002・FR-038（上限は FR-038） |
| バックアップの形（M2） | `backupFileName(日付)`（`yohaku-backup-YYYYMMDD.yohaku`）・見出しの組み立てと読み取り（識別子・形式の版・反復の回数の範囲）・区切りの nonce と AAD の組み立て・「残りが 1 MiB + 16 バイト以下なら最後の区切り」の判定・ZIP の名前と形の確かめ・manifest の組み立てと照合（件数・金額の合計）・断る条件の型（形式が違う・版が新しい・パスワードが違う・壊れている・空きが足りない）とその理由の文。パスワードの確かめ（8〜256 字）も持つ。理由の文のアプリ名は `app_name.dart` の定数から引く | FR-044 |
| 取り込みの確かめ | 受け取った画像の枚数（1 回に 30 枚まで）と形式（JPEG・PNG・HEIC）を確かめる。`pickImages` に上限 30 を渡して超える枚数を選ばせず、それでも 31 枚以上を受け取ったときは断り、取り込みを始めずに「1 回に 30 枚まで」と示す。ほかの形式は「読めない画像」の空のカードにする。「読めない画像」（ほかの形式・壊れた画像・`recognize` の失敗）のカードは、ほかの空のカードと同じく金額を入れれば保存でき、金額が空のままは保存できない（FR-028・ADR 0001）`[assumed]`。値は `security.md` と同じ | FR-025 |

## 操作の一覧

| 操作 | 中身 | FR | 使う差し替え口 | 書く表 |
|---|---|---|---|---|
| 月を出す | その月のエントリ・定期項目を読み、回を求め、日ごとの合計と予定の有無を出す。予定の読み取りは別に行う（`async.md` の ⑦）。`SettingsRepository` から `week_start`・`visible_calendars` を読み、`visible_calendars` を `eventsIn` に渡す。読んだ予定で ⑥（`fixLinkDate`）を行う。段 1 の実装は `app/lib/usecase/show_month.dart` の `ShowMonth`: 今日を 1 回だけ取り、`inMonth` を読んで `totalMonth` で集計し、グリッド・日ごとの合計・サマリーを返す（書き込みはしない）。週の始まりは `SettingsRepository` から `week_start` を読んで決める（行がない・`monday` 以外は日曜。`MonthView.weekStart` で返す）。定期項目・予定（⑥・⑦）は段 3・段 4 が足す | FR-032・FR-019 | `EntryRepository`・`RecurringRepository`・`EventSource`・`SettingsRepository`・`Clock` | `entries`（紐づけの日付の直しだけ。`db.md` の「予定との紐づけ」） |
| 月のサマリーを出す | 今月の支出（実績）・この先の予定支出（今月の残り）・今月の予定収入。予算・比較・評価・グラフは出さない。今月の支出（実績）は日付が今月の 1 日から今日までの支出、予定支出は明日から月末までの支出、予定収入は明日から月末までの収入（今日以前の収入は数えない）の合計で、どれも定期項目の未保存の回を含み、`skipped = 1` は数えない（G-012） `[assumed]`。表示中の月が今月以外のときは、その月の値を同じ分け方（今日との比べ）で出し、見出しを「N月の支出（実績）」「N月の予定支出」「N月の予定収入」にする（過去の月は全額が実績、先の月は全額が予定。今月の値に固定しない）`[assumed]`。段 1 の実装は `ShowMonth` が返す `MonthView.summary`（`month_totals.dart` の `MonthSummary`）で、定期項目の回は段 4 が足す | FR-034 | 月を出すと同じ | なし |
| 日を出す | その日の予定とエントリ（実績・予定・定期の回）。回の「この回だけ修正／スキップ」、エントリの編集・削除・追加、予定に金額を付ける。保存した定期項目の回（`recurring_id` がある行）には削除を出さない `[assumed]`（`db.md` の「データのライフサイクル」）。段 1 の実装は、エントリの一覧・編集・削除・追加の部分: `ShowDay`（`app/lib/usecase/show_day.dart`。今日を 1 回だけ取り、`onDay` を読み、各行に実績か予定かを付け、スキップした回を数えずに支出と収入の合計を出す。書き込みはしない）・`EditEntry`（`edit_entry.dart`。入力の確かめが外れたら DB に触れず欄と理由を返し、通れば 1 トランザクションで `update` する。直す行がなければ「見つからない」。発生元は変えない）・`DeleteEntry`（`delete_entry.dart`。定期の回なら DB に触れずに断り、それ以外は 1 トランザクションで `delete` し、確定のあとに `checkpointWal` を呼ぶ。画像を消す処理は段 2 の YOH-034 が足す）。画面は `app/lib/ui/day_screen.dart`（日の詳細）・`entry_row.dart`（一覧の 1 行）・`entry_screen.dart`（直す形）で、これらの操作だけを呼ぶ | FR-033 | `EntryRepository`・`RecurringRepository`・`EventSource`・`Clock` | `entries`・`event_links` |
| 手入力で保存する | 金額だけ必須。日付は今日か選んだ日、種別は支出が初期値。発生元は作るときの日付で決める: 明日以後なら `one_off`（単発の予定。FR-018）、今日以前なら `manual`。作ったあとで日付を編集しても発生元は変えない `[assumed]`。実装は `app/lib/usecase/save_manual_entry.dart` の `SaveManualEntry`: 今日を 1 回だけ取り、入力の確かめが外れたら DB に触れず欄と理由を返し、通れば 1 トランザクションで `save` する。画面（`app/lib/ui/entry_screen.dart`）はこの操作だけで保存し、欄の確かめ（日付を含む）は `app/lib/domain/manual_entry_form.dart` が受け持つ | FR-031・FR-018 | `EntryRepository`・`Clock` | `entries` |
| 取り込む | `imagePaths` を読んで `sweep`（④）→ 撮る・写真から複数枚を選ぶ（上限 30）・スクリーンショットを選ぶ → 取り込みの確かめ → `putPending` → 別の isolate で 1 枚ずつ順に OCR し、読み終えたカードから順に出す（`async.md` の ③・④） | FR-025・FR-030 | `ImagePicker`・`ImageStore`・`TextRecognizer`・`EntryRepository` | なし |
| 確認カードを保存する | 金額が正の整数のときだけ保存できる（ADR 0001）。入力の確かめ → `save`（`import_key` 付きで 1 トランザクション）→ 確定のあとに設定 `delete_image_after_ocr` を読み、0 なら `commit` → `setImagePath`、1 なら `delete`（`image_path` は入れない）。画像は `db.md` の「画像」と上の「画像の書き込みの順とトランザクション」のとおり。押せるのは読み終えたカードだけで、保存と捨てるは利用者が押した順に行う | FR-029・FR-030 | `EntryRepository`・`ImageStore`・`SettingsRepository` | `entries` |
| カードを捨てる | 確認カードを保存しないで閉じる・次へ送る。`ImageStore.delete` でその画像をその場で消し、DB は書かない。取り込みの画面ごと閉じたときは、残りのカードをすべて同じように捨てる | FR-038 | `ImageStore` | なし |
| 定期項目を管理する | 一覧（名前・周期・目安金額・次回の日付）、追加・編集・終了・削除（`async.md` の ①・②）、各回の履歴。次回の日付は明日以後の最初の回（スキップした回を飛ばす。なければ出さない）。終了は終了日を今日にする編集で、① を通る。明日以後の保存した回（修正・スキップしたもの）は ADR 0003 のとおり残す。開始日が明日以後の項目には終了を出さない（削除だけ）。履歴は、先頭に次回を「予定」として 1 行出し（次回がなければ出さない）、その下に今日以前の回（保存した回と未保存の回）を新しい順に出す（`design/mock/a-paper-gray/recurring.html`） `[assumed]` | FR-035 | `RecurringRepository`・`EntryRepository`・`Clock` | `recurring_items`・`entries` |
| 定期項目の登録の案内を出す | 登録画面に、カードの引き落としを定期項目にしないよう 1 行で案内する（二重計上を避ける）。確認や閉じる操作を求めない `[assumed]` | FR-017 | なし | なし |
| 予定に金額を付ける | 日の詳細で端末の予定を選び、金額を入れる。操作が受け取る値は、金額・利用先（初期値は予定の題）・メモ（初期値は空）で、画面には金額の欄だけを出す `[assumed]`。種別は支出、利用先・内容は予定の題、日付は予定の開始日が初期値 `[assumed]`。題が 100 字（書記素で数える）を超えるときは、利用先の初期値を題の先頭の 100 字にし、そのまま保存できる。保存の前に入力の確かめを通し、外れたら保存しない。`title_snapshot` には題を切り詰めずに写す `[assumed]`。`source = 'one_off'` のエントリと `event_links` の行を 1 トランザクションで作る（`db.md` の「予定との紐づけ」）。権限をまだ求めていなければ、選ぶ前に `listCalendars` で求める | FR-019 | `EventSource`・`EntryRepository`・`Clock` | `entries`・`event_links` |
| カレンダーを選ぶ | `listCalendars` の一覧から表示するものを選ぶ | FR-022 | `EventSource`・`SettingsRepository` | `settings` |
| 週の始まりを選ぶ | 設定の「週の始まり」で日曜か月曜を選ぶと、すぐ `week_start`（`sunday`・`monday`）を保存する。月表示は次に出すときに読んで反映する。実装は `app/lib/usecase/week_start_setting.dart` の `WeekStartSetting`（`read` は行がない・知らない値なら日曜、`save` は `set` を 1 回呼び、例外はそのまま返す）。画面（`app/lib/ui/settings_screen.dart`）は保存の途中の 2 回目の押下を受けず、失敗したら元の選びに戻す | FR-032 | `SettingsRepository` | `settings` |
| 予定を作る | OS 標準の作成画面を開く | FR-023 | `EventSource` | なし |
| CSV を書き出す | 下の「CSV」 | FR-036 | `EntryRepository`・`RecurringRepository`・`Clock`・`ShareTarget` | なし |
| バックアップを書き出す（M2） | 下の「バックアップ（FR-044）」 | FR-044 | `BackupRepository`・`ImageStore`・`BackupCipher`・`StorageInfo`・`Clock`・`ShareTarget` | なし |
| バックアップを調べる（M2） | 選ぶ → 見出し → 空き → パスワード → 復号・展開 → 版 → 一時の SQLite → 件数を返す。何も置き換えない | FR-044 | `BackupFilePicker`・`StorageInfo`・`BackupCipher`・`BackupRepository`・`ImageStore` | なし（`restore/` だけ） |
| バックアップで置き換える（M2） | 調べたあとの確認で「置き換える」を選んだときだけ呼ぶ。1 トランザクションで置き換え、画像を入れ替える | FR-044 | `BackupRepository`・`ImageStore` | 4 つの表すべて |

### CSV（FR-036）

- 列は 日付、種別、金額、利用先・内容、状態、発生元、メモ の 7 列（「利用先・内容」で 1 列）。見出しの行は日本語 `[assumed]`
- 行は `skipped = 0` のエントリと、まだ保存していない今日以前の定期項目の回（回の計算で求める）。スキップした回と
  未来の未保存の回は入れない `[assumed]`
- 列ごとの作り方（`db.md` の `entries`・`recurring_items`）:

| 列 | エントリの行 | 未保存の定期項目の回 |
|---|---|---|
| 日付 | `date`（`YYYY-MM-DD`） | 回の計算が求めた日 |
| 種別 | `kind`（支出／収入） | `recurring_items.kind` |
| 金額 | `amount_yen`（円の整数。桁区切りなし） | `recurring_items.amount_yen`（目安金額） |
| 利用先・内容 | `payee`（NULL は空欄） | `recurring_items.name` |
| 状態 | 列にない。`date` と `Clock` の今日から求める（日付 ≤ 今日は実績、ほかは予定。FR-005） | 同じ（今日以前だけなので実績） |
| 発生元 | `source`（画像取り込み／手入力／定期項目／単発の予定） | 定期項目 |
| メモ | `memo`（NULL は空欄） | 空欄 |

- 種別・状態・発生元は画面と同じ日本語で書く
- 文字コードは UTF-8（BOM 付き。表計算ソフトで開けるように）、改行は CRLF、引用は RFC 4180 `[assumed]`
- 利用先とメモの列は、先頭が `=`・`+`・`-`・`@`・タブ・CR なら頭に `'` を付ける（表計算ソフトでの数式の注入を防ぐ。
  `security.md` の「CSV」） `[assumed]`
- ファイル名は純粋な関数 `csvFileName(日付)` が返す `yohaku-YYYYMMDD.csv`（書き出した日。FR-041）。アプリの一時領域の `exports/` に作り、`ShareTarget` に渡す。
  書き出しの始めに `exports/` を空にし、`ShareTarget` から戻ったら一時ファイルを消す（`async.md` の ⑧） `[assumed]`。
  どこに送るかはユーザーが選び、アプリは送らない（NFR-004）

### バックアップ（FR-044）

ファイルの形・経路・断る条件・既にあるデータの扱いは `db.md` の「バックアップのファイル」、暗号は ADR 0014、パスワードは ADR 0011。

- **書き出す**: パスワードの確かめ（8〜256 字・2 回が同じ）→ `exports/` を空にする → `StorageInfo`（ファイルの大きさの 2 倍 + 64 MiB を見積もり、足りなければ断る）→
  `BackupRepository.readAll` と `ImageStore.read` から平文の ZIP を `exports/` に作る → 1 MiB ごとに `BackupCipher.seal` で封じて `backupFileName(今日)` のファイルにする（平文の ZIP はすぐ消す）→
  `ShareTarget.shareFile` → 戻ったら消す。パスワードは画面の状態にだけ持ち、操作が終わったら捨てる
- **調べる**: `BackupFilePicker.pick` → 見出し（形式が違う・版が新しいをここで返す）→ `StorageInfo`（空きが足りない）→ パスワード → `openKey`・鍵の確かめの印（パスワードが違う。`close` して入れ直せる）→
  区切りごとの `open` で平文の ZIP → ZIP の展開（壊れている）→ `schemaVersion` の確かめ（版が新しい）→ `BackupRepository.stage`（壊れている）→ 件数と書き出した日時を返す。
  どの断る条件も `restore/` を消して終わり、今のデータは変わらない
- **置き換える**: `BackupRepository.replaceAll` → `ImageStore.replaceAll` → `.bak` を消す → `restore/` を消す。`replaceAll` が失敗したら、画像には触れず、今のまま
- 画面は「パスワード」「件数の確認」「理由」の 3 種類を出すだけで、確認の画面は「置き換える」と「やめる」の 2 つだけを持つ

## M2 の FR

M2 の FR（FR-039〜FR-044）の層と決まり。どれも `[assumed]` の既定で、ADR 0004・0005・0009 の範囲に収まる（FR-044 は ADR 0011・0014。実際のレシートは使わないとした ADR 0005 は変えない。FR-043 の道具は外のディレクトリを渡されたときの集計だけで、本物を渡すかはマスターの任意。G-016）。

| FR | 要件 | 層 | 操作／関数／道具・決まり | TC |
|---|---|---|---|---|
| FR-039 | REQ-023 | ビルドの設定 | アプリの操作はない。版とビルドの番号は `app/pubspec.yaml` の `version` の 1 か所から両 OS に渡す | TC-109・TC-110 |
| FR-040 | REQ-144 | ドメインの関数 | 「回の計算」に土日祝の調整の引数を持たせない。戻り値に調整の情報を持たせない。祝日のデータを置かない（G-004） | TC-111・TC-115 |
| FR-041 | REQ-146 | ドメインの関数・各 OS の設定 | 下の「名前（FR-041）」 | TC-112 |
| FR-042 | REQ-151 | 点検 | アプリの操作はない。`scripts/check_roadmap.sh` が確かめる | TC-113 |
| FR-043 | REQ-156 | アプリの外の道具 | 下の「外のサンプルの道具（FR-043）」 | TC-114 |
| FR-044 | REQ-150 | 差し替え口・ドメインの関数・操作 | 上の「バックアップの差し替え口（FR-044）」・ドメインの関数「バックアップの形」・操作の一覧の 3 つ・上の「バックアップ（FR-044）」 | TC-117〜TC-122 |

### 名前（FR-041）

- 名前は `app/lib/domain/app_name.dart` の 1 か所に置く。表示名は `appDisplayName = '余白'`、ファイル名の頭は `appFileStem = 'yohaku'`
- 純粋な関数 `csvFileName(日付)` が `yohaku-YYYYMMDD.csv` を、`backupFileName(日付)` が `yohaku-backup-YYYYMMDD.yohaku` を返す（どちらも `appFileStem` から作る。FR-044）
- 各 OS の表示名を書くのは、iOS の `Info.plist` の `CFBundleDisplayName` と、Android の `strings.xml` の `app_name` だけ
- TC-112 で探す文字列は「余白」と `yohaku-`。識別子（`pubspec` の `name`・bundle ID・applicationId・`--dart-define` のキー）は数えない

### 外のサンプルの道具（FR-043）

道具は `app/tool/ocr_samples/external.py <外のディレクトリ> <結果の JSONL> --date --os --device --model --commit`（5 つとも必須）。

- 外のディレクトリには `samples.json` と同じ形の一覧と、id ごとの画像（png・jpg・jpeg・heic）を置く。要る鍵は `id`・`condition`・`total`・`date`・`store`。作った画像だけにかける点検は、外の一覧にはかけない
- ファイルを開く前に、ディレクトリ・結果のファイル・画像のパスを `realpath` で解く。レポジトリの中なら何も読まず、1 で終わる
- 一覧の形が違う・画像がない・id が重なるときも、1 で終わる
- 集計と行は `metrics.py` の `aggregate`・`format_rows` を使い、11 列の「記録の形」で出す
- 結果は標準出力にだけ出し、ファイルに書かず、通信しない
- 端末で外の画像を読んで結果の JSONL を作る手順は、M2 の FR に入れない（G-062。M3）。層 B の `ocr_accuracy_test.dart` は
  今のまま作った画像だけを読み、外のディレクトリを読む口を足さない（ADR 0005・NFR-015）。
  道具は、マスターが任意で用意した JSONL（G-016）と外のディレクトリを渡されたときの集計だけを受け持つ。TC-114 は偽の一覧と画像で確かめる
- 道具は OCR を動かさない。項目ごとの一致率は、外の一覧の正解の値と、端末が読んだ結果の JSONL（第 2 引数）を `metrics.py` で突き合わせて出す。
  したがって FR-043 の「外のディレクトリを渡して一致率を出す」は、端末の読み取りの結果の JSONL が手元にあることを前提にする
  （REQ-156 の「同じ道具に渡せる」は、M2 ではこの集計の口まで。JSONL を作る手順は G-062 が受け持つ） `[assumed]`

## テスト

- ドメインの関数と操作は、差し替え口の偽物を使って `flutter test` で端末なしに確かめ、`scripts/check.sh` から動かす（RK-007）
- `BackupCipher` の framing（見出し・区切り・nonce・AAD・最後の区切り）は、偽物の `BackupCipher`（鍵つきの印を付ける代わりの実装）で端末なしに確かめる（TC-117〜TC-120）。
  本物の AES-GCM と PBKDF2 は、両 OS の実機で既知の値と、OS をまたいだ読み込みで確かめる（TC-122）
- `EventSource`・`TextRecognizer`・`ImagePicker`・`ShareTarget`・`BackupFilePicker` の OS の実装は、両 OS の実機で手で確かめる
  （`tests/test-plan.md`）
