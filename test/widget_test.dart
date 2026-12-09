import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:gym_bench/main.dart';
import 'package:gym_bench/models/drill.dart';
import 'package:gym_bench/services/drill_repository.dart';
import 'package:gym_bench/services/favorites_repository.dart';
import 'package:gym_bench/widgets/drill_card.dart';

class MemoryFavorites implements FavoritesRepository {
  @override
  List<Drill> loadFavorites() => [];

  @override
  Future<void> save(Drill drill) async {}

  @override
  Future<void> remove(String id) async {}
}

void main() {
  testWidgets('GymBench displays loaded exercises',
      (WidgetTester tester) async {
    // Simulate a wide browser tab to guard against a narrow fixed-width layout.
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = DrillRepository(
      client: MockClient((request) async {
        expect(request.url, DrillRepository.endpoint);
        return http.Response(
          '{"success":true,"data":[{"exerciseId":"1","name":"Bench Press","instructions":["Press the bar upward"],"targetMuscles":["pectorals"],"secondaryMuscles":["triceps"],"bodyParts":["chest"],"equipments":["barbell"],"gifUrl":"https://static.exercisedb.dev/media/example.gif"},{"exerciseId":"2","name":"squat","instructions":["Step:1 Sit back and lower your hips."],"targetMuscles":["quadriceps"],"secondaryMuscles":["glutes"],"bodyParts":["legs"],"equipments":["dumbbell"]}]}',
          200,
        );
      }),
    );

    await tester.pumpWidget(
      GymBenchApp(
        repository: repository,
        favoritesRepository: MemoryFavorites(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('GymBench Exercises'), findsOneWidget);
    expect(find.text('Make every rep count.'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Press the bar upward'), findsOneWidget);
    expect(
      tester.getSize(find.byType(DrillCard).first).width,
      greaterThan(900),
    );

    await tester.enterText(find.byType(TextField), 'squat');
    await tester.pumpAndSettle();
    expect(find.text('Showing 1 of 2 exercises'), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'quadriceps'));
    await tester.pumpAndSettle();
    expect(find.text('Showing 1 of 2 exercises'), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'exercise that does not exist',
    );
    await tester.pumpAndSettle();
    expect(find.text('No exercises match your search'), findsOneWidget);
    expect(find.textContaining('Step:1'), findsNothing);
  });
}
