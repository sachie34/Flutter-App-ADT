import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_bench/main.dart';

void main() {
  testWidgets('GymBench opens with sample drills and scrolls to the last drill',
      (WidgetTester tester) async {
    await tester.pumpWidget(const GymBenchApp());

    expect(find.text('GymBench Drills'), findsOneWidget);
    expect(find.text('Barbell Bench Press'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Chest-Supported Dumbbell Row'),
      200,
      scrollable: find.byType(Scrollable),
    );

    expect(find.text('Chest-Supported Dumbbell Row'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
