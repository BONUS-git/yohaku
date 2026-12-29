import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/domain/entry.dart';
import 'package:yohaku/domain/entry_state.dart';
import 'package:yohaku/domain/local_date.dart';

// 状態の判定（FR-005・G-012）。今日は引数で受け取る。ネットワークなし。
void main() {
  final today = LocalDate(2026, 12, 15);

  test('TC-012 G-012 の境目（今日）: 今日 2026-12-15 に対し、2026-12-15 と 2026-12-14 は実績', () {
    expect(entryStateOf(LocalDate.parse('2026-12-15'), today), EntryState.actual);
    expect(entryStateOf(LocalDate.parse('2026-12-14'), today), EntryState.actual);
  });

  test('TC-013 G-012 の境目（明日）: 今日 2026-12-15 に対し、2026-12-16 と 2027-01-01 は予定', () {
    expect(entryStateOf(LocalDate.parse('2026-12-16'), today), EntryState.planned);
    expect(entryStateOf(LocalDate.parse('2027-01-01'), today), EntryState.planned);
  });
}
