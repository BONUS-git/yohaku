# DB 設計方針（データのライフサイクル）

M1 の保存の形と、データを作る・保つ・消す決まり。M2 の FR（FR-039〜FR-043）は表と列を足さない（末尾の「M2 の FR」）。前提は ADR 0001（金額が読めないエントリは保存しない）・
ADR 0003（今日以前の回を変更・削除の前に保存する）・ADR 0004（端末内の SQLite と drift）・ADR 0006（保存した回を
エントリの表に置く）・ADR 0007（暗号化は OS に任せる）・ADR 0008（OS のバックアップから外す）、NFR-003・NFR-008・NFR-011・
NFR-013・NFR-017。サーバー側の DB はない（`architecture.md`）。後に続く `async.md`・`api.md` は、この文書の表と
トランザクションの単位を前提にする。暗号化・OS のバックアップ・ログ・写真の保持と消去の守りは `security.md`。図は `diagrams/er.md`（表）と `diagrams/occurrence-states.md`（エントリと回の状態）。

## 受け持つ FR

- FR-001 — エントリを 1 つの表 `entries` で持つ（表）
- FR-002 — 金額は円の正の整数で、`CHECK (amount_yen > 0 …)` で金額のない行を作らない（表。同じ CHECK の上限 `amount_yen <= 9999999999` は FR-038）
- FR-003 — 種別は `expense` か `income` のどちらか（表）
- FR-004 — 日付の初期値の今日は画面が入れ、表は日付を必須にする（表）
- FR-007 — 発生元は `image`・`manual`・`recurring`・`one_off` のどれか（表）
- FR-008 — カテゴリ・費目・予算・評価の列を持たない（表）
- FR-009 — 定期項目のテンプレートを `recurring_items` で持つ（表）
- FR-010 — 6 種類の周期を列と CHECK で持つ（表）
- FR-011 — その月にない日は保存せず、回の計算が末日にする（表）
- FR-012 — 修正した回はエントリの行として、テンプレートと別の金額を持つ（保存した定期項目の回）
- FR-013 — スキップは回の行の `skipped = 1` で持つ（保存した定期項目の回）
- FR-016 — 合計は `skipped = 0` の行だけを数え、保存した回のある枠ではルールの回を求めない（保存した定期項目の回）
- FR-019 — 予定への金額の紐づけを `event_links` に持ち、カレンダーには書かない（予定との紐づけ）
- FR-020 — 単発の予定を使わなければ行がないだけで、ほかの表に影響しない（表）
- FR-037 — 画像はアプリの保存領域にだけ置き、自動削除の設定とエントリの削除で消す（データのライフサイクルの「画像」）
- FR-038 — 保存しないで閉じたカードの画像はその場で消し、エントリの行を作らない（データのライフサイクルの「画像」）

## 置き場所と共通の決まり

- drift の SQLite 1 ファイル（`yohaku.sqlite`）を、OS がアプリごとに分けた保存領域（iOS は Application Support、
  Android はアプリの内部の領域）に置く（NFR-003・NFR-008） `[assumed]`
- 開くたびに `PRAGMA journal_mode = WAL`・`PRAGMA foreign_keys = ON`・`PRAGMA secure_delete = ON`（消した行を
  上書きする）にする `[assumed]`
- 暗号化はアプリでせず、OS のファイルの暗号化に任せる（ADR 0007）
- DB（`yohaku.sqlite` と `-wal`・`-shm`）・`.bak`・`images/` を OS のバックアップと端末間の移行から外す（ADR 0008）
- 日付は端末のローカルの暦日を `YYYY-MM-DD` の TEXT で持つ。時刻とタイムゾーンは持たない `[assumed]`
  （実績と予定の分け方は暦日だけで決まる。G-012）
- 金額は円の INTEGER。小数は持たない（FR-002・NFR-018）
- 作った時刻 `created_at`・直した時刻 `updated_at` は ISO 8601 の TEXT（並べ順と CSV の安定のため） `[assumed]`
- 保存を伴う 1 つの操作は 1 つのトランザクションにする（`api.md` の「層」）。例外は、確定のあとに別の 1 文で行う
  `setImagePath`（画像の参照）と、月を出すの中の `fixLinkDate`（⑥。直す紐づけごとに 1 トランザクション）。
  `api.md` の「画像の書き込みの順とトランザクション」・`async.md` の ③・⑥

## 表

### `entries`（エントリ）

| 列 | 型 | 制約 | 中身 |
|---|---|---|---|
| `id` | INTEGER | PRIMARY KEY | |
| `amount_yen` | INTEGER | NOT NULL, CHECK (amount_yen > 0 AND amount_yen <= 9999999999) | 金額（FR-002・ADR 0001。上限は FR-038・`security.md` の「経路ごとの断る条件と流量の上限」 `[assumed]`） |
| `kind` | TEXT | NOT NULL, CHECK (kind IN ('expense','income')) | 種別（FR-003） |
| `date` | TEXT | NOT NULL | 日付（FR-004。初期値の今日は画面が入れる） |
| `payee` | TEXT | NULL 可 | 利用先・内容（自由入力。FR-008） |
| `memo` | TEXT | NULL 可 | メモ |
| `source` | TEXT | NOT NULL, CHECK (source IN ('image','manual','recurring','one_off')) | 発生元（FR-007） |
| `image_path` | TEXT | NULL 可 | 画像の保存領域からの相対パス（FR-037） |
| `import_key` | TEXT | NULL 可, UNIQUE | 取り込みのカードごとの鍵（二度押しでも 1 行。`async.md` の ③） `[assumed]` |
| `recurring_id` | INTEGER | NULL 可, REFERENCES recurring_items(id) ON DELETE SET NULL | 保存した回のもとの定期項目 |
| `skipped` | INTEGER | NOT NULL DEFAULT 0, CHECK (skipped IN (0,1)) | スキップした回（FR-013） |
| `created_at`・`updated_at` | TEXT | NOT NULL | |

- 索引: `date`（月表示の読み取り）。UNIQUE (`recurring_id`, `date`)（1 つの回は 1 行。ADR 0003）
- CHECK: `skipped = 1` は `source = 'recurring'` の行だけ。`recurring_id` があるのは `source = 'recurring'` の行だけ `[assumed]`
- **状態の列は持たない。** 状態は読むたびに日付と今日から求める（FR-005・FR-006・G-012。`async.md`）
- **カテゴリ・費目・予算・評価の列は持たない**（FR-008）
- 単発の予定は `source = 'one_off'` のエントリ（FR-018）で、手入力で明日以後の日付で作ったもの（`api.md` の
  「手入力で保存する」）と、予定に金額を付けて作ったもの（日付は問わない。「予定との紐づけ」）。作ったあとで日付を
  編集しても `source` は変えない。
  単発の予定を使わなければその行がないだけで、ほかの表と読み取りは変わらない（FR-020）
- 開始残高（NFR-013）は M1 では持たない。足すときは別の表（例: `opening_balance`）を「保存の形式の版と移す処理」で
  足すだけで、`entries` の形を変えない（`gaps.md` の G-010）

### `recurring_items`（定期項目のテンプレート）

| 列 | 型 | 制約 | 中身 |
|---|---|---|---|
| `id` | INTEGER | PRIMARY KEY | |
| `name` | TEXT | NOT NULL | 名前（自由入力。FR-009） |
| `kind` | TEXT | NOT NULL, CHECK (kind IN ('expense','income')) | 種別 |
| `amount_yen` | INTEGER | NOT NULL, CHECK (amount_yen > 0 AND amount_yen <= 9999999999) | 目安金額（FR-012。上限は FR-038） |
| `start_date` | TEXT | NOT NULL | 開始日 |
| `end_date` | TEXT | NULL 可, CHECK (end_date IS NULL OR end_date >= start_date) | 終了日（任意） |
| `generate_from` | TEXT | NOT NULL | 回を求める起点（ADR 0003。作るときは `start_date`） |
| `period` | TEXT | NOT NULL, CHECK (period IN ('weekly','biweekly','monthly','every_n_months','yearly','months')) | 周期（FR-010） |
| `weekday` | INTEGER | NULL 可, 1〜7（月〜日） | 毎週・隔週の曜日 |
| `anchor_date` | TEXT | NULL 可 | 隔週の起点日 |
| `day_of_month` | INTEGER | NULL 可, 1〜31 | 毎月・N ヶ月ごと・毎年・月を指定の日 |
| `month_end` | INTEGER | NOT NULL DEFAULT 0 | 1 なら「月末」（毎月・N ヶ月ごと・月を指定） |
| `interval_months` | INTEGER | NULL 可, 2〜12 | N ヶ月ごとの N `[assumed]` |
| `anchor_month` | TEXT | NULL 可 | N ヶ月ごとの起点月（`YYYY-MM`） |
| `month` | INTEGER | NULL 可, 1〜12 | 毎年の月 |
| `months_mask` | INTEGER | NULL 可, 1〜4095 | 月を指定の対象の月（ビット 0 が 1 月） `[assumed]` |
| `created_at`・`updated_at` | TEXT | NOT NULL | |

- 周期ごとに要る列を CHECK で縛る `[assumed]`: 毎週は `weekday`、隔週は `weekday` と `anchor_date`、毎月は
  `day_of_month` か `month_end = 1`、N ヶ月ごとは `interval_months`・`anchor_month` と日、毎年は `month` と
  `day_of_month`、月を指定は `months_mask` と日。要らない列は NULL
- その月にない日（31 日指定の 2 月など）を末日にする扱いは保存しない。回の計算（`api.md` のドメインの関数）が求める（FR-011）
- 土日祝の調整の列は持たない（`gaps.md` の G-004。FR-040）

### `event_links`（予定への金額の紐づけ）

| 列 | 型 | 制約 | 中身 |
|---|---|---|---|
| `entry_id` | INTEGER | PRIMARY KEY, REFERENCES entries(id) ON DELETE CASCADE | 金額を持つエントリ（`source = 'one_off'`） |
| `calendar_id` | TEXT | NOT NULL | 端末のカレンダーの識別子 |
| `event_id` | TEXT | NOT NULL | 端末の予定の識別子（iOS は eventIdentifier、Android は Events._ID） |
| `external_id` | TEXT | NULL 可 | OS がくれる同期をまたぐ識別子（iOS は calendarItemExternalIdentifier、Android は SYNC_ID）があれば `[assumed]` |
| `instance_start` | TEXT | NOT NULL | 紐づけた予定（繰り返しの予定はその回）の開始 |
| `recurring_event` | INTEGER | NOT NULL, CHECK (recurring_event IN (0,1)) | 紐づけた予定が繰り返しか（突き合わせ方を分ける。「予定との紐づけ」） |
| `title_snapshot` | TEXT | NOT NULL | 紐づけたときの予定の題の写し |
| `all_day` | INTEGER | NOT NULL | 終日の予定か |

- 金額・日付・種別はエントリの行が持つ。`event_links` は「どの予定の金額か」だけを持つ
- 紐づけは端末の中だけにあり、カレンダーには書かない（FR-019・FR-024）

### `settings`（設定）

key-value の表（`key` TEXT PRIMARY KEY・`value` TEXT）。M1 の鍵 `[assumed]`:

| 鍵 | 値 | FR |
|---|---|---|
| `visible_calendars` | 表示するカレンダーの識別子の JSON の配列（未設定ならすべて） | FR-022 |
| `week_start` | `sunday` か `monday`（既定は `sunday`） | FR-032 |
| `delete_image_after_ocr` | `0` か `1`（既定は `0`） | FR-037 |

## 保存した定期項目の回

ADR 0003 が保存する回と、修正した回・スキップした回は、どれも `entries` の行（`source = 'recurring'`・
`recurring_id` あり）にする（ADR 0006）。

- 修正した回（FR-012）: その回の金額・内容を持つ行。テンプレートの変更は届かない
- スキップした回（FR-013）: `skipped = 1` の行。金額はそのときのテンプレートの目安金額を入れる（CHECK を満たすため。合計には数えない）。
  スキップの取り消しは `skipped = 0` に戻し、行は残す（その後は修正した回と同じ扱い） `[assumed]`
- 変更・削除の前に保存した回（ADR 0003）: その時点のテンプレートの金額・名前・日付で入れる
- 回の日付は M1 では直せない（1 回だけ日付を動かす操作は FR にない） `[assumed]`
- 1 つの回は (`recurring_id`, `date`) の UNIQUE で 1 行に決まる。変更・削除の前の保存は `INSERT OR IGNORE` で、すでにある行を
  上書きしない（冪等。`async.md` の ①）。回だけの修正・スキップは、その行がなければ作り、あれば書き換える `[assumed]`
- 月表示・月のサマリー・日の詳細の合計は `skipped = 0` の行だけを数える（FR-016）
- 保存した回がある「枠」（ADR 0003 の定義）では、その定期項目のルールの回を求めない。回の計算は、定期項目ごとに
  保存した回の日付の一覧を受け取って枠を除く（FR-016・NFR-011）

## データのライフサイクル（作る・保つ・消す）

M1 で端末に置くデータの種類ごとに、作る時（どの操作・処理で作るか）・保つ間（どこに、いつまで、何と結び付けて持つか）・
消す時（消える時機と、連鎖して消えるもの・残るもの）を書く。共通の決まり:

- 期限や件数で自動に消すデータはない。消すのは利用者の操作と、下に書いた決まった時機だけ（NFR-017）
- 行の削除は物理削除で、`PRAGMA secure_delete = ON` で消した行を上書きする。削除のトランザクションの確定のあとに
  `PRAGMA wal_checkpoint(TRUNCATE)` を行い、`-wal` に消した行を残さない `[assumed]`
- 金額のない行は作らない（ADR 0001。表の CHECK）。保存しないで閉じたものは行にならない
- どのデータも OS のファイルの暗号化に任せ（ADR 0007）、OS のバックアップと端末間の移行から外す（ADR 0008）

### エントリ（手入力・取り込み・単発の予定）

- 作る: 「保存」の操作で 1 トランザクションで 1 行を作る。手入力（FR-031）、確認カードの保存（FR-029。`import_key` 付きで
  二度押しでも 1 行。`async.md` の ③）、単発の予定（FR-018）。OCR の結果だけでは作らない（`security.md` の「LLM と OCR の結果に任せない決まり」）
- 保つ: `yohaku.sqlite` の `entries` に、利用者が消すまで持つ。期限で消さない（NFR-017）。画像は `image_path`、
  予定は `event_links` で結び付ける
- 消す: 「日を出す」（`api.md`）の削除の操作だけ。1 トランザクションで行を消し、`event_links` の行は ON DELETE CASCADE で
  一緒に消える。確定のあとに `image_path` の画像を消す（下の「画像」）。CSV で書き出したファイルは端末の外にあり、消えない

### 保存した定期項目の回

- 作る: 回の「この回だけ修正／スキップ」（FR-012・FR-013）と、定期項目の変更・終了・削除の前の保存（ADR 0003・`async.md` の ①・②）。
  `source = 'recurring'`・`recurring_id` ありの `entries` の行で、`INSERT OR IGNORE` で 1 つの回を 1 行にする（ADR 0006）
- 保つ: `entries` に、もとの定期項目と `recurring_id` で結び付けて持つ。期限で消さない。テンプレートの変更は届かない
  （上の「保存した定期項目の回」）
- 消す: 定期項目の削除（下の「定期項目を消すとき」）だけで消える。回ごとの削除の操作は持たず、数えないときはスキップにする
  `[assumed]`（行を消すと、その枠でルールの回がまた出るか、実績の回が黙って消えるため。ADR 0003）。「過去の実績を残す」で
  残って `recurring_id` が NULL になった行は普通のエントリと同じに消せる

### 定期項目（テンプレート）

- 作る: 「定期項目を管理する」の追加の操作（FR-009・FR-035）
- 保つ: `recurring_items` に持つ。変更・終了のたびに `generate_from` を進める（ADR 0003）。終了日を過ぎても残し、一覧と
  履歴に出す（FR-035）
- 消す: 削除の操作だけ（FR-015。下の「定期項目を消すとき」）

### 定期項目を消すとき（FR-015）

どちらも 1 トランザクションで、先に今日以前の未保存の回を保存してから行う（ADR 0003・`async.md` の ②）。

- 「過去の実績を残す」: 明日以後の保存した回（修正・スキップしたもの）を消し、テンプレートを消す。残る今日以前の行の
  `recurring_id` は ON DELETE SET NULL で NULL になり、`source = 'recurring'` のまま普通のエントリとして残る
- 「一緒に消す」: その定期項目の保存した回をすべて消してから、テンプレートを消す

### 予定への金額の紐づけ（`event_links`）

- 作る: 予定に金額を付ける操作（FR-019）で、`source = 'one_off'` のエントリと同じトランザクションで作る
- 保つ: 金額を持つエントリと `entry_id` で結び付けて、エントリがある間持つ。カレンダーには書かない（FR-019・FR-024）。
  予定が消えても紐づけとエントリは残し、保存した日付と `title_snapshot` で出す（下の「予定との紐づけ」）
- 消す: エントリを消すと ON DELETE CASCADE で一緒に消える。紐づけだけを外す操作は M1 にない `[assumed]`。端末の予定は
  変わらない

### 設定（`settings`）

- 作る: 設定の画面で初めて値を変えたとき、その鍵の行を作る。行がない鍵は既定の値で読む（上の「`settings`（設定）」）
- 保つ: `settings` に、次に変えるまで持つ。`visible_calendars` にもうないカレンダーの識別子は、読むときに飛ばす `[assumed]`
- 消す: 行を消す操作はない。値を変えると上書きする。アプリを消すと OS が消す（下の「アプリを消したとき」）

### 画像（FR-037・FR-038）

- 作る: 取り込み（FR-025）。取り込み中の画像は `images/pending/` に置く。撮った写真を写真アプリに保存せず、選んだ写真の
  もとのファイルは変えない。選択の部品が作るキャッシュの写しは、`images/pending/` に移したらすぐに消す `[assumed]`
- 保つ: 保存（`save`）の確定のあとに `images/` に移し、別の 1 文（`setImagePath`）で `image_path` を入れる `[assumed]`
  （`save` は `image_path` を入れない。移す前や入れる前に止まったら、行は残り `image_path` は NULL のまま。`save` は戻さず、
  指されない画像は `async.md` の ④ で消える。`api.md` の「画像の書き込みの順とトランザクション」）。保存したエントリの画像は `images/` に置き、エントリが指す間だけ保つ。
  画像はアプリの保存領域にだけ置き、写真アプリやほかのアプリの領域には書かない（NFR-004・NFR-008）
- 消す: `security.md` の「写真の保持と消去」と同じ時と条件で消す。
  - 保存しないで閉じた・次へ送ったカードの画像は、その場で消す（FR-038。`api.md` の「カードを捨てる」）。エントリの行は作らない
  - 「OCR 後に画像を自動削除する」（FR-037）が有効なら、保存のあとに消す。有効にしたあとの保存に効き、それより前の画像は
    エントリを消すまで残す `[assumed]`。消した画像の `image_path` は入れない
  - エントリを消すと画像も消す（FR-037）。トランザクションの確定のあとにファイルを消す。消し損ねた画像と、取り込みの途中で
    閉じたときの画像は、次の取り込みの始めの掃除で消える（`async.md` の ④）
  - アプリを消すと、OS がすべて消す
  - 選んだ写真のもとのファイルは消さない

### OCR の結果

- 作る: 取り込みの 1 枚ごとに、別の isolate で読んだ結果を確認カードの下書きにする（`async.md` の ③）
- 保つ: メモリの確認カードの間だけ持つ。DB・ファイル・ログには書かず、読んだ文字の行も保存しない `[assumed]`
  （`security.md` の「ログに出さないもの」）。保存の操作のあとに残るのは、利用者が確かめた値が入る `entries` の列だけ
- 消す: カードを保存した・閉じた・次へ送った・アプリが閉じたときに、メモリから消える

### 保存の形式を移す前の写し（`yohaku.sqlite.v<前の版>.bak`）

- 作る: 保存の形式を移す処理（`async.md` の ⑤）の前に、DB ファイルを写す（下の「保存の形式の版と移す処理」）
- 保つ: アプリの保存領域に、次の版への移行が済むまで持つ。DB と同じく OS のバックアップから外す（ADR 0008）
- 消す: 次の版へ移せたあとに消す `[assumed]`。それまでは、写したあとに消したエントリと画像のパスの行が写しに残る。
  写しは画面に出さず、DB を戻すことにだけ使う

### CSV の一時ファイル

- 作る: CSV の書き出し（FR-036）で、アプリの一時領域の `exports/` に作る（`async.md` の ⑧）
- 保つ: 共有の画面に渡している間だけ持つ
- 消す: 共有の画面から戻ったら消す。残ったものは次の書き出しの始めに `exports/` を空にして消す（`security.md` の「CSV」）。
  利用者が送った先の写しは端末の外にあり、アプリは消せない

### アプリを消したとき

- OS がアプリの保存領域（`yohaku.sqlite`・`-wal`・`-shm`・`.bak`・`images/`）と一時領域をすべて消す
- OS のバックアップと端末間の移行から外しているので（ADR 0008）、入れ直しても戻らない。持ち出せるのは、前に書き出した
  CSV（FR-036）と、M2 のバックアップのファイル（REQ-150・ADR 0011）だけ
- 端末のカレンダーの予定と、選んだ写真のもとのファイルは残る（アプリが書かないため）

### 消したあとに残るもの

| 消す操作 | 一緒に消えるもの | 残るもの |
|---|---|---|
| エントリの削除 | `event_links` の行・画像 | 端末の予定・選んだ写真のもとのファイル・書き出した CSV |
| 定期項目の削除（過去の実績を残す） | テンプレート・明日以後の保存した回 | 今日以前の保存した回（`recurring_id` が NULL の普通のエントリ） |
| 定期項目の削除（一緒に消す） | テンプレート・保存した回のすべて | なし（保存した回の画像はない） |
| 画像の自動削除 | 画像のファイル | エントリの行 |
| アプリの削除 | 端末に置いたすべて | 端末の予定・選んだ写真のもとのファイル・書き出した CSV |

## 予定との紐づけ（RK-005）

端末の予定の識別子は、OS の同期や予定の編集で変わる・消えることがある（`open-questions.md` の RK-005）。

月表示が読んだその月の予定（`EventSource` の `eventsIn` の結果）と、その月に日付があるエントリの `event_links` を
突き合わせる。突き合わせ方は、紐づけた予定が繰り返しかどうか（`recurring_event`）で分ける `[assumed]`。

- 繰り返しでない予定（`recurring_event = 0`）: `event_id` だけで探し、なければ `external_id` だけで探す。
  `instance_start` は突き合わせに使わない。見つかって予定の開始が `instance_start` と違えば（予定の日付が動いた）、
  エントリの `date` と `instance_start` を、見つかった予定の開始に 1 トランザクションで直す（`async.md` の ⑥）
- 繰り返しの予定（`recurring_event = 1`）: `event_id`（なければ `external_id`）と `instance_start` の組で回を決める。
  回の日付は直さない（1 回だけ動かした回は OS が別の回として返すため、見つからなければ下の付け直しに進む）
- 上で見つからなければ、同じカレンダー・同じ題・同じ日の予定がちょうど 1 つのときだけ付け直す（`event_id`・
  `external_id`・`instance_start`・`recurring_event` を書き換える） `[assumed]`
- 予定が表示している月の外へ動いたときは、その月の読み取りでは見つからず、下のとおり保存した日付のまま出す `[assumed]`
- それ以外（予定が消えた・候補が 0 か 2 つ以上・権限がない）は、保存した日付と `title_snapshot` のまま、
  単発の予定として出し続ける。金額は消えず、別の予定にも付かない。知らせや確認は出さない（確認の作業を増やさない。`brief.md` 2）
- 突き合わせは月表示の読み取りの中で行い、別の処理を持たない（`async.md` の ⑥）

## 保存の形式の版と移す処理（NFR-017・RK-006）

- drift の `schemaVersion` で版を持つ。M1 の最初の公開は版 1
- 版を上げるときは、drift の `MigrationStrategy.onUpgrade` に版ごとの手順（1→2、2→3…）を書き、1 つのトランザクションで
  移す。途中で失敗したら戻し、DB は前の版のまま残る。次に開くときにやり直す（`async.md` の ⑤）
- データを捨てる移行（表を消して作り直す）は書かない。列を消すときも、中身を新しい列か表に移してから消す
- 移す前に DB ファイルの写し（`yohaku.sqlite.v<前の版>.bak`）をアプリの保存領域に作り、移せたら次の版の移行まで残し、
  次の版へ移せたあとに消す `[assumed]`（「データのライフサイクル」）
- 版を下げる（新しい版の DB を古いアプリで開く）ときは開かずに知らせる。データは消さない `[assumed]`
- 版ごとの表の形を `app/drift_schemas/` に書き出し、drift の `SchemaVerifier` で、各版から最新の版へ移したときに
  形が合いデータが残ることを確かめるテストを書く。テストは `flutter test` で端末なしに、`scripts/check.sh` から
  ネットワークなしで動かす（RK-006・RK-007）
- 機種変更時の移行は M1 の外（`gaps.md` の G-006。M1 は CSV の書き出しだけ）

## 月表示の読み方（RK-008）

- 1 か月の `entries` を `date` の索引で 1 回の問い合わせで読む（紐づけは LEFT JOIN）
- 定期項目は全件を読む（個人の定期項目は数十件の規模で、全件でも軽い） `[assumed]`。保存した回はその月の `entries` に含まれる
- 回の計算は読んだ行から純粋な Dart で求め、DB を何度も引かない（`api.md` のドメインの関数）
- 予定の読み取りは別に行い、先に出せるほうを出す（`async.md` の ⑦）。時間は両 OS の実機で測り `report.md` に記録する

## M2 の FR

- FR-040: 調整の列も祝日の表も持たず、保存の形式の版を上げない
- FR-039・FR-041・FR-042・FR-043: 表を使わない
