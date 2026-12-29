import 'package:flutter_test/flutter_test.dart';
import 'package:yohaku/main.dart';
import 'package:yohaku/usecase/save_manual_entry.dart';
import 'package:yohaku/usecase/show_month.dart';

import 'support/fake_clock.dart';
import 'support/memory_entry_repository.dart';

// TC-132: 骨組みのルートの部品に Semantics の identifier（app-root）が付いている。ネットワークなし。
void main() {
  testWidgets('TC-132 ルートの部品に Semantics の identifier app-root が付く', (tester) async {
    final handle = tester.ensureSemantics();
    final repo = MemoryEntryRepository();
    final clock = FakeClock(testToday);
    await tester.pumpWidget(YohakuApp(showMonth: ShowMonth(repo, clock), saveManualEntry: SaveManualEntry(repo, clock)));
    expect(find.bySemanticsIdentifier('app-root'), findsOneWidget);
    handle.dispose();
  });
}
