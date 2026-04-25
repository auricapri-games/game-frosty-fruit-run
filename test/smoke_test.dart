import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_frosty_fruit_run/main.dart';

void main() {
  testWidgets('app boots without crashing', (tester) async {
    await tester.pumpWidget(const GameFrostyFruitRunApp());
    // Drain the splash auto-navigation timer + animations.
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
