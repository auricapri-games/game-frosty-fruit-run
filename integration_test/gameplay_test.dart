// Real integration test for Frosty Fruit Run.
//
//  1. App boots — Splash auto-navigates to Home which shows the JOGAR
//     button.
//  2. Tapping JOGAR opens the Gameplay screen; SCORE indicator appears.
//  3. The d-pad mutates state — player can move or rotate facing.
//  4. The hint text fades out after the first interaction (factory
//     bug-bounty checklist #2: tutorial must hide on first input).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:game_frosty_fruit_run/main.dart';
import 'package:game_frosty_fruit_run/screens/gameplay_screen.dart';
import 'package:game_frosty_fruit_run/widgets/dpad_controls.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('home -> gameplay — UI renders, dpad responds, hint hides',
      (tester) async {
    await tester.pumpWidget(const GameFrostyFruitRunApp());

    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('JOGAR'), findsOneWidget);

    await tester.tap(find.text('JOGAR'));
    await tester.pumpAndSettle();

    expect(find.byType(GameplayScreen), findsOneWidget);
    expect(find.byType(DpadControls), findsOneWidget);
    expect(find.text('SCORE'), findsOneWidget);

    expect(
      find.textContaining('D-PAD'),
      findsOneWidget,
      reason: 'tutorial hint must be present before first interaction',
    );

    final right = find.byKey(const Key('dpad_right'));
    expect(right, findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await tester.tap(right);
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.pump(const Duration(milliseconds: 400));

    final opacity = tester.widget<AnimatedOpacity>(
      find.ancestor(
        of: find.textContaining('D-PAD'),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(
      opacity.opacity,
      0.0,
      reason: 'tutorial hint must hide after first input',
    );
  });
}
