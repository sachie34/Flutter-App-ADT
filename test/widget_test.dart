import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:gym_bench/main.dart';
import 'package:gym_bench/services/drill_repository.dart';

void main() {
  testWidgets('Shows loading then API exercises', (tester) async {
    final pending = Completer<http.Response>();
    await tester.pumpWidget(GymBenchApp(
        repository:
            DrillRepository(client: MockClient((_) => pending.future))));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete(http.Response(
        '{"success":true,"data":[{"exerciseId":"1","name":"API post title","instructions":["API post body"],"targetMuscles":["pectorals"],"secondaryMuscles":["triceps"],"bodyParts":["chest"],"equipments":["barbell"],"gifUrl":"https://static.exercisedb.dev/media/example.gif"}]}',
        200));
    await tester.pumpAndSettle();
    expect(find.text('API post title'), findsOneWidget);
    expect(find.text('pectorals'), findsOneWidget);
    expect(find.text('barbell'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('Retry recovers from server failure', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
        GymBenchApp(repository: DrillRepository(client: MockClient((_) async {
      calls++;
      return calls == 1
          ? http.Response('error', 500)
          : http.Response(
              '{"success":true,"data":[{"exerciseId":"1","name":"Recovered post","instructions":["Body"],"targetMuscles":["pectorals"],"secondaryMuscles":["triceps"],"bodyParts":["chest"],"equipments":["barbell"],"gifUrl":"https://static.exercisedb.dev/media/example.gif"}]}',
              200);
    }))));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Recovered post'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(calls, 2);
  });

  testWidgets('Shows an empty state', (tester) async {
    await tester.pumpWidget(GymBenchApp(
        repository: DrillRepository(
            client: MockClient((_) async =>
                http.Response('{"success":true,"data":[]}', 200)))));
    await tester.pumpAndSettle();
    expect(find.text('No exercises available.'), findsOneWidget);
  });
}
