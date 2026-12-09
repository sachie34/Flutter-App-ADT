import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:gym_bench/main.dart';
import 'package:gym_bench/services/drill_repository.dart';

void main() {
  testWidgets('GymBench displays loaded exercises',
      (WidgetTester tester) async {
    final repository = DrillRepository(
      client: MockClient((request) async {
        expect(request.url, DrillRepository.endpoint);
        return http.Response(
          '{"success":true,"data":[{"exerciseId":"1","name":"Bench Press","instructions":["Press the bar upward"],"targetMuscles":["pectorals"],"secondaryMuscles":["triceps"],"bodyParts":["chest"],"equipments":["barbell"],"gifUrl":"https://static.exercisedb.dev/media/example.gif"},{"exerciseId":"2","name":"squat","instructions":["Step:1 Sit back and lower your hips."],"targetMuscles":["quadriceps"],"secondaryMuscles":["glutes"],"bodyParts":["legs"],"equipments":["dumbbell"]}]}',
          200,
        );
      }),
    );

    await tester.pumpWidget(GymBenchApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('GymBench Exercises'), findsOneWidget);
    expect(find.text('Make every rep\ncount.'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Press the bar upward'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'squat');
    await tester.pumpAndSettle();
    expect(find.text('Showing 1 of 2 exercises'), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('quadriceps').last);
    await tester.pumpAndSettle();
    expect(find.text('Showing 1 of 2 exercises'), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);
    expect(find.textContaining('Step:1'), findsNothing);
  });
}
