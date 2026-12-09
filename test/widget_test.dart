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
          '{"success":true,"data":[{"exerciseId":"1","name":"Bench Press","instructions":["Press the bar upward"],"targetMuscles":["pectorals"],"secondaryMuscles":["triceps"],"bodyParts":["chest"],"equipments":["barbell"],"gifUrl":"https://static.exercisedb.dev/media/example.gif"}]}',
          200,
        );
      }),
    );

    await tester.pumpWidget(GymBenchApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('GymBench Exercises'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Press the bar upward'), findsOneWidget);
  });
}
