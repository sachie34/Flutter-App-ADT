import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:gym_bench/models/drill.dart';
import 'package:gym_bench/models/drill_result.dart';
import 'package:gym_bench/providers/drill_provider.dart';
import 'package:gym_bench/providers/favorites_provider.dart';
import 'package:gym_bench/screens/drill_detail_screen.dart';
import 'package:gym_bench/screens/drill_list_screen.dart';
import 'package:gym_bench/screens/favorites_screen.dart';
import 'package:gym_bench/services/drill_repository.dart';
import 'package:gym_bench/services/favorites_repository.dart';

const drill = Drill(
    id: '1',
    title: 'Chest-supported dumbbell row with a controlled eccentric',
    instructions: [
      'Set up with your chest supported.',
      'Complete the movement with control.'
    ],
    targetMuscles: [
      'latissimus dorsi',
      'trapezius'
    ],
    equipments: [
      'dumbbells',
      'incline bench'
    ]);

class MemoryFavorites implements FavoritesRepository {
  @override
  List<Drill> loadFavorites() => [drill];
  @override
  Future<void> save(Drill drill) async {}
  @override
  Future<void> remove(String id) async {}
}

class SampleRepository extends DrillRepository {
  @override
  Future<DrillResult> fetchResult() async => DrillResult(
      drills: [drill], isFromCache: true, savedAt: DateTime(2026, 12, 10));
}

void main() {
  for (final screen in <Widget>[
    const DrillListScreen(),
    const DrillDetailScreen(drill: drill),
    const FavoritesScreen()
  ]) {
    testWidgets(
        '${screen.runtimeType} supports narrow screens, large text and system insets',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider(
                create: (_) =>
                    FavoritesProvider(repository: MemoryFavorites())),
            ChangeNotifierProvider(
                create: (_) => DrillProvider(repository: SampleRepository())
                  ..loadDrills()),
          ],
          child: MaterialApp(
              builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(2),
                      padding: const EdgeInsets.only(bottom: 34)),
                  child: child!),
              home: screen)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(SafeArea), findsWidgets);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
