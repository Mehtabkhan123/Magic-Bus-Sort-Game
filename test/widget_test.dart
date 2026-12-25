import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jam_sorting_game/main.dart';

void main() {
  testWidgets('launches Home Screen and navigates to Level 1', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: JamSortingApp(),
      ),
    );

    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 60));
    });
    await tester.pump();

    expect(find.text('MAGIC'), findsOneWidget);
    expect(find.text('BUS SORT'), findsOneWidget);
    expect(find.text('JAM PUZZLE'), findsOneWidget);
    expect(find.text('PLAY'), findsOneWidget);
    expect(find.text('CHALLENGE'), findsOneWidget);
    expect(find.text('LEVEL 1'), findsOneWidget);
    expect(find.text('SHOP'), findsOneWidget);
    expect(find.text('1,250'), findsOneWidget);

    // Tap PLAY and verify transition to the Flame GameScreen overlays.
    await tester.tap(find.text('PLAY'));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Potion Express'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('Shuffle'), findsOneWidget);
    expect(find.text('+1 Slot'), findsOneWidget);
  });
}
