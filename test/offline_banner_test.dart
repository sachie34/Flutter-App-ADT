import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_bench/widgets/offline_banner.dart';

void main() {
  testWidgets('Offline banner animates in and fits a narrow screen',
      (tester) async {
    tester.view.physicalSize = const Size(280, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: OfflineBanner(isOffline: false)),
      ),
    );
    expect(find.text("You're offline"), findsNothing);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: OfflineBanner(isOffline: true)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("You're offline"), findsOneWidget);
    expect(find.text('Showing your last saved exercises'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        "You're offline. Showing your last saved exercises.",
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
