/// 保存の形式の版 1 の DDL（`db.md` の「表」。ADR 0017）。コード生成は使わず、SQL をそのまま流す。
///
/// 今あるのは `entries` と `settings`。`recurring_items`・`event_links` は、使うチケットが
/// 公開の前は版 1 のまま足す `[assumed]`（`db.md` の「保存の形式の版と移す処理」）。
/// `entries.recurring_id` の `REFERENCES recurring_items(id) ON DELETE SET NULL` は、表を足す変更が付ける
/// （今は `recurring_id` が NULL の行しかなく、親の表がないまま外部キーを張らない）。
const int schemaVersion1 = 1;

/// 版 1 の `entries` の列（`PRAGMA table_info` の順）。
const List<String> entriesColumns = [
  'id',
  'amount_yen',
  'kind',
  'date',
  'payee',
  'memo',
  'source',
  'image_path',
  'import_key',
  'recurring_id',
  'skipped',
  'created_at',
  'updated_at',
];

const List<String> schemaV1Statements = [
  '''
CREATE TABLE entries (
  id INTEGER PRIMARY KEY,
  amount_yen INTEGER NOT NULL
    CHECK (typeof(amount_yen) = 'integer' AND amount_yen > 0 AND amount_yen <= 9999999999),
  kind TEXT NOT NULL CHECK (kind IN ('expense','income')),
  date TEXT NOT NULL,
  payee TEXT,
  memo TEXT,
  source TEXT NOT NULL CHECK (source IN ('image','manual','recurring','one_off')),
  image_path TEXT,
  import_key TEXT UNIQUE,
  recurring_id INTEGER,
  skipped INTEGER NOT NULL DEFAULT 0 CHECK (skipped IN (0,1)),
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  CHECK (skipped = 0 OR source = 'recurring'),
  CHECK (recurring_id IS NULL OR source = 'recurring'),
  UNIQUE (recurring_id, date)
)''',
  'CREATE INDEX entries_date ON entries (date)',
  settingsCreateStatement,
];

/// `settings` の表。`IF NOT EXISTS` は、表を足す前の版 1 の古い DB を開くときにも同じ文を流すため。
const String settingsCreateStatement =
    'CREATE TABLE IF NOT EXISTS settings (key TEXT PRIMARY KEY, value TEXT)';

/// 版 1 の `settings` の列。
const List<String> settingsColumns = ['key', 'value'];
