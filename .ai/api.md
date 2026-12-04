# API 設計方針（層の境目と差し替え口）

M1 のアプリの中の層の分け方と、OS に触れる部品を隠す差し替え口。前提は ADR 0004（端末内の Flutter の構成）・
NFR-012（予定の取得を差し替えられる作り）と、`db.md` の表・`async.md` の操作の中で動く処理。

## 受け持つ FR

- FR-017 — 定期項目の登録画面で、カードの引き落としを登録しないよう短く案内する（操作の一覧）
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
  `transaction` で囲む `[assumed]`
- 権限は、それを使う操作が最初に要るときに理由を示して求める（NFR-005）。断られても、その権限を使わない操作は動く（NFR-006）。
  権限ごとの求める時と断られたときの動きは `security.md` の「権限」

## 差し替え口

OS や外の部品に触れるものは Dart の抽象クラスにし、操作は抽象クラスだけを使う。実装は起動時に 1 か所で渡す `[assumed]`。

### `EventSource`（予定の取得。NFR-012）

| メソッド | 引数 | 結果 | FR |
|---|---|---|---|
| `listCalendars` | なし | カレンダーの一覧（識別子・名前・色）／権限なし／使えない | FR-021・FR-022 |
| `eventsIn` | カレンダーの識別子の集合・期間（開始日・終了日） | 予定の一覧（`event_id`・`external_id`・`calendar_id`・題・開始・終了・終日・繰り返しか）／権限なし／使えない | FR-021 |
| `openCreateScreen` | 初期の日付 | OS 標準の作成画面を開く。作られた予定は次の読み取りで出る | FR-023 |

- **書き込みのメソッドを持たない**（FR-024）。予定の作成・編集は OS 標準の画面に任せる
- 結果は「予定の一覧」「権限なし」「使えない」のどれかの型で返し、例外で操作を止めない。権限なし・使えないときは、
  月表示は予定なしで続ける（NFR-006）
- 実装は iOS は EventKit、Android は CalendarContract（ADR 0004）。Google Calendar API の直接連携に替えるときは、
  この差し替え口の実装を足すだけで、操作と画面は変わらない（`gaps.md` の G-007）

### `TextRecognizer`（文字の認識）

| メソッド | 引数 | 結果 | FR |
|---|---|---|---|
| `recognize` | 画像のパス | 文字の行の一覧（文字列・位置の矩形・確からしさ）／失敗 | FR-026 |

- 実装は同梱した PP-OCR を ONNX Runtime Mobile で動かすもの（ADR 0004）。iOS の Vision に替えられる
- 端末内だけで処理し、通信しない（NFR-004）。時間は NFR-009 で測る

### そのほかの差し替え口

| 差し替え口 | 責務 | 主なメソッド |
|---|---|---|
| `ImagePicker` | カメラで撮る・写真から複数枚を選ぶ（OS の選択画面を使い、写真の権限を求めない。`security.md` の「権限」） | `takePhoto`・`pickImages` |
| `ImageStore` | 画像をアプリの保存領域の `images/pending/`・`images/` に置く・移す・消す（`db.md` の「画像」）。パスはアプリが作り（UUID）、`images/` の外を指すパスを断る | `putPending`・`commit`・`delete`・`sweep` |
| `Clock` | 端末のローカルの今日 | `today` |
| `ShareTarget` | ファイルを OS の共有の画面に渡す | `shareFile` |
| `EntryRepository` | `entries`・`event_links` の読み書き | `inMonth`・`onDay`・`save`・`saveOccurrences`（INSERT OR IGNORE）・`delete`・`allForExport` |
| `RecurringRepository` | `recurring_items` の読み書き | `all`・`save`・`update`・`delete` |
| `SettingsRepository` | `settings` の読み書き | `get`・`set` |

偽物（テスト用の実装）を差し替え口ごとに作り、操作を端末なしで確かめる（RK-007）。

## ドメインの関数

どれも純粋な Dart で、引数だけから結果を出す。

| 関数 | 中身 | FR |
|---|---|---|
| 状態の判定 | 日付と今日から実績か予定か（今日は実績。G-012） | FR-005・FR-006（`async.md`） |
| 回の計算 | 定期項目・期間・保存した回の日付から、求める回を出す（末日の扱い・起点・枠。ADR 0003） | FR-010・FR-011・FR-016（`db.md`） |
| レシートの読み取り | 文字の行から、合計金額（「合計」などのキーワードの近くの金額）・日付（和暦・西暦・区切りの書式）・店名（上部の行）だけを取り出す。取れない項目は空 | FR-026・FR-027・FR-028 |
| 月の集計 | 日ごとの支出・収入、実績と予定の分け、月のサマリーの 3 つの値。`skipped = 1` は数えない | FR-032・FR-034・FR-016 |
| CSV の組み立て | 行から 7 列の CSV の文字列を作る | FR-036 |
| 入力の確かめ | 保存の前に、金額（1〜9,999,999,999 円の整数）・利用先（100 字まで）・メモ（1,000 字まで）・定期項目の名前（100 字まで）を確かめ、外れた欄と理由を返す。エントリと定期項目を保存する操作（手入力・確認カード・エントリの編集・回の修正・定期項目の追加と編集）はどれもこれを通し、外れたら保存しない。値は `security.md` の「経路ごとの断る条件と流量の上限」と同じ。字数は書記素（見た目の 1 文字）で数える `[assumed]`。金額の範囲は `db.md` の CHECK でも守る | FR-002・FR-038（上限は FR-038） |
| 取り込みの確かめ | 選んだ画像の枚数（1 回に 30 枚まで）と形式（JPEG・PNG・HEIC）を確かめる。超える枚数は選ばせず、ほかの形式は「読めない画像」の空のカードにする。値は `security.md` と同じ | FR-025 |

## 操作の一覧

| 操作 | 中身 | FR | 使う差し替え口 | 書く表 |
|---|---|---|---|---|
| 月を出す | その月のエントリ・定期項目を読み、回を求め、日ごとの合計と予定の有無を出す。予定の読み取りは別に行う（`async.md` の ⑦）。週の始まりは `settings` | FR-032 | `EntryRepository`・`RecurringRepository`・`EventSource`・`SettingsRepository`・`Clock` | `entries`（紐づけの日付の直しだけ。`db.md` の「予定との紐づけ」） |
| 月のサマリーを出す | 今月の支出（実績）・この先の予定支出（今月の残り）・今月の予定収入。予算・比較・評価・グラフは出さない | FR-034 | 月を出すと同じ | なし |
| 日を出す | その日の予定とエントリ（実績・予定・定期の回）。回の「この回だけ修正／スキップ」、エントリの編集・削除・追加、予定に金額を付ける。保存した定期項目の回（`recurring_id` がある行）には削除を出さない `[assumed]`（`db.md` の「データのライフサイクル」） | FR-033 | `EntryRepository`・`RecurringRepository`・`EventSource`・`Clock` | `entries`・`event_links` |
| 手入力で保存する | 金額だけ必須。日付は今日か選んだ日、種別は支出が初期値。発生元は `manual`（単発の予定は `one_off`） | FR-031 | `EntryRepository`・`Clock` | `entries` |
| 取り込む | 撮る・写真から複数枚を選ぶ・スクリーンショットを選ぶ。1 枚ずつ OCR し、確認カードを順に出す（`async.md` の ③・④） | FR-025 | `ImagePicker`・`ImageStore`・`TextRecognizer` | なし |
| 確認カードを保存する | 金額が正の整数のときだけ保存できる（ADR 0001）。`import_key` 付きで 1 トランザクション。画像は `db.md` の「画像」のとおり | FR-029 | `EntryRepository`・`ImageStore`・`SettingsRepository` | `entries` |
| 定期項目を管理する | 一覧（名前・周期・目安金額・次回の日付）、追加・編集・終了・削除（`async.md` の ①・②）、各回の履歴 | FR-035 | `RecurringRepository`・`EntryRepository`・`Clock` | `recurring_items`・`entries` |
| 定期項目の登録の案内を出す | 登録画面に、カードの引き落としを定期項目にしないよう 1 行で案内する（二重計上を避ける）。確認や閉じる操作を求めない `[assumed]` | FR-017 | なし | なし |
| カレンダーを選ぶ | `listCalendars` の一覧から表示するものを選ぶ | FR-022 | `EventSource`・`SettingsRepository` | `settings` |
| 予定を作る | OS 標準の作成画面を開く | FR-023 | `EventSource` | なし |
| CSV を書き出す | 下の「CSV」 | FR-036 | `EntryRepository`・`RecurringRepository`・`Clock`・`ShareTarget` | なし |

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
- ファイル名は `yohaku-YYYYMMDD.csv`（書き出した日）。アプリの一時領域の `exports/` に作り、`ShareTarget` に渡す。
  書き出しの始めに `exports/` を空にし、`ShareTarget` から戻ったら一時ファイルを消す（`async.md` の ⑧） `[assumed]`。
  どこに送るかはユーザーが選び、アプリは送らない（NFR-004）

## テスト

- ドメインの関数と操作は、差し替え口の偽物を使って `flutter test` で端末なしに確かめ、`scripts/check.sh` から動かす（RK-007）
- `EventSource`・`TextRecognizer`・`ImagePicker`・`ShareTarget` の OS の実装は、両 OS の実機で手で確かめる
  （`tests/test-plan.md`）
