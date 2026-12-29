import 'local_date.dart';

/// 種別（FR-003）。DB の値は [dbValue]。
enum EntryKind {
  expense('expense'),
  income('income');

  const EntryKind(this.dbValue);
  final String dbValue;

  static EntryKind fromDb(String value) =>
      EntryKind.values.firstWhere((k) => k.dbValue == value, orElse: () => throw FormatException('知らない種別: $value'));
}

/// 発生元（FR-007）。DB の値は [dbValue]。
enum EntrySource {
  image('image'),
  manual('manual'),
  recurring('recurring'),
  oneOff('one_off');

  const EntrySource(this.dbValue);
  final String dbValue;

  static EntrySource fromDb(String value) => EntrySource.values
      .firstWhere((s) => s.dbValue == value, orElse: () => throw FormatException('知らない発生元: $value'));
}

/// 状態（FR-005）。DB の列には持たず、日付と今日から求める（`entry_state.dart`）。
enum EntryState { actual, planned }

/// 保存する前のエントリ。金額は円の整数（呼び出し側が入力の確かめを通したもの）。
/// [payee]・[memo] の空文字は保存で NULL になる。
class NewEntry {
  const NewEntry({
    required this.amountYen,
    required this.kind,
    required this.date,
    required this.source,
    this.payee,
    this.memo,
  });

  final int amountYen;
  final EntryKind kind;
  final LocalDate date;
  final EntrySource source;
  final String? payee;
  final String? memo;
}

/// 直したエントリの値（直せる 5 項目だけ。発生元・画像・定期の列は変えない）。
/// [payee]・[memo] の空文字は保存で NULL になる。
class EntryChange {
  const EntryChange({
    required this.amountYen,
    required this.kind,
    required this.date,
    this.payee,
    this.memo,
  });

  final int amountYen;
  final EntryKind kind;
  final LocalDate date;
  final String? payee;
  final String? memo;
}

/// 保存したエントリ（`db.md` の `entries` の 13 列）。状態の列は持たない。
class Entry {
  const Entry({
    required this.id,
    required this.amountYen,
    required this.kind,
    required this.date,
    required this.payee,
    required this.memo,
    required this.source,
    required this.imagePath,
    required this.importKey,
    required this.recurringId,
    required this.skipped,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int amountYen;
  final EntryKind kind;
  final LocalDate date;
  final String? payee;
  final String? memo;
  final EntrySource source;
  final String? imagePath;
  final String? importKey;
  final int? recurringId;
  final bool skipped;
  final String createdAt;
  final String updatedAt;
}
