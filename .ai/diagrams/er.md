# 図: 表（ER）

- FR: FR-001, FR-002, FR-003, FR-005, FR-007, FR-008, FR-009, FR-010, FR-012, FR-013, FR-016, FR-019, FR-022, FR-032, FR-037, FR-038
- ADR: 0001, 0003, 0006
- 確かめた M: M1

対応する文書は `db.md` の「表」と「保存した定期項目の回」。drift の SQLite 1 ファイル（`yohaku.sqlite`）の 4 つの表
`entries`・`recurring_items`・`event_links`・`settings` を、列・型・主キー（PK）・外部キー（FK）・一意（UK）のとおりに写す。
列の注記は `db.md` の表の制約の列と同じ順（NOT NULL か NULL 可・CHECK・既定・中身）で、列ごとに書く。
周期ごとに要る列を縛る CHECK と、表をまたぐ CHECK（`skipped`・`recurring_id` と `source`）は `db.md` の表の下の節に書く。

- `entries` は手入力・取り込み・単発の予定のエントリと、保存した定期項目の回（`source = 'recurring'`・`recurring_id` あり。
  修正・スキップ・変更と削除の前の保存。ADR 0003・ADR 0006）を持つ。1 つの回は UNIQUE (`recurring_id`, `date`) で 1 行
- エントリから見て定期項目は 0 か 1 つ（`recurring_id` は NULL 可。手入力・取り込み・単発の予定と、「過去の実績を残す」で残った行は NULL）
- `recurring_items` を消すと、残る回の `recurring_id` は ON DELETE SET NULL で NULL になる（「過去の実績を残す」）。
  外部キーは `recurring_items` を足す YOH-037 が付ける（G-073。今の `entries` は `recurring_id` が NULL の行だけ）
- `entries` を消すと、`event_links` の行は ON DELETE CASCADE で一緒に消える
- `settings` はほかの表と結び付かない key-value の表で、M1 の鍵は `visible_calendars`・`week_start`・`delete_image_after_ocr` の 3 つ
- 状態（実績・予定）の列はどの表にもない。読むたびに日付と今日から求める（FR-005）

```mermaid
erDiagram
    recurring_items |o--o{ entries : "recurring_id（ON DELETE SET NULL）"
    entries ||--o| event_links : "entry_id（ON DELETE CASCADE）"

    entries {
        INTEGER id PK
        INTEGER amount_yen "NOT NULL・CHECK 1〜9999999999・金額（ADR 0001・上限は FR-038）"
        TEXT kind "NOT NULL・CHECK expense か income"
        TEXT date "NOT NULL・YYYY-MM-DD・索引"
        TEXT payee "NULL 可"
        TEXT memo "NULL 可"
        TEXT source "NOT NULL・CHECK image・manual・recurring・one_off"
        TEXT image_path "NULL 可・images/ からの相対"
        TEXT import_key UK "NULL 可・取り込みのカードごと"
        INTEGER recurring_id FK "NULL 可・UNIQUE (recurring_id, date)"
        INTEGER skipped "NOT NULL・CHECK 0 か 1・既定 0"
        TEXT created_at "NOT NULL"
        TEXT updated_at "NOT NULL"
    }

    recurring_items {
        INTEGER id PK
        TEXT name "NOT NULL"
        TEXT kind "NOT NULL・CHECK expense か income"
        INTEGER amount_yen "NOT NULL・CHECK 1〜9999999999・目安金額（上限は FR-038）"
        TEXT start_date "NOT NULL"
        TEXT end_date "NULL 可・CHECK start_date 以後"
        TEXT generate_from "NOT NULL・回を求める起点（ADR 0003）"
        TEXT period "NOT NULL・CHECK weekly・biweekly・monthly・every_n_months・yearly・months"
        INTEGER weekday "NULL 可・1〜7"
        TEXT anchor_date "NULL 可・隔週の起点日"
        INTEGER day_of_month "NULL 可・1〜31"
        INTEGER month_end "NOT NULL・既定 0・1 なら月末"
        INTEGER interval_months "NULL 可・2〜12"
        TEXT anchor_month "NULL 可・YYYY-MM"
        INTEGER month "NULL 可・1〜12"
        INTEGER months_mask "NULL 可・1〜4095"
        TEXT created_at "NOT NULL"
        TEXT updated_at "NOT NULL"
    }

    event_links {
        INTEGER entry_id PK, FK "source = one_off のエントリ"
        TEXT calendar_id "NOT NULL"
        TEXT event_id "NOT NULL"
        TEXT external_id "NULL 可"
        TEXT instance_start "NOT NULL"
        INTEGER recurring_event "NOT NULL・CHECK 0 か 1"
        TEXT title_snapshot "NOT NULL"
        INTEGER all_day "NOT NULL"
    }

    settings {
        TEXT key PK "visible_calendars・week_start・delete_image_after_ocr"
        TEXT value "鍵ごとの値（db.md）"
    }
```
