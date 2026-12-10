import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:gym_bench/main.dart';
import 'package:gym_bench/models/drill.dart';
import 'package:gym_bench/services/drill_repository.dart';
import 'package:gym_bench/services/favorites_repository.dart';

class MemoryFavorites implements FavoritesRepository {
  final saved = <String, Drill>{};
  bool fail = false;
  @override
  List<Drill> loadFavorites() => saved.values.toList();
  @override
  Future<void> save(Drill drill) async {
    if (fail) throw StateError('write failed');
    saved[drill.id] = drill;
  }

  @override
  Future<void> remove(String id) async {
    if (fail) throw StateError('write failed');
    saved.remove(id);
  }
}

void main() {
  const drill = Drill(
      id: '1',
      title: 'Bench press',
      instructions: ['Set up.', 'Press.'],
      targetMuscles: ['pectorals'],
      equipments: ['barbell']);
  testWidgets('List to detail to Favorites, reopen details and remove',
      (tester) async {
    final favorites = MemoryFavorites();
    await tester.pumpWidget(GymBenchApp(
      favoritesRepository: favorites,
      repository: DrillRepository(
          client: MockClient((_) async => http.Response(
              jsonEncode({
                'success': true,
                'data': [drill.toJson()]
              }),
              200))),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add Bench Press to favorites'));
    await tester.pumpAndSettle();
    expect(favorites.saved.containsKey('1'), isTrue);
    expect(find.text('1'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove Bench Press from favorites'));
    await tester.pumpAndSettle();
    expect(favorites.saved, isEmpty);

    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();
    expect(find.text('Exercise Details'), findsOneWidget);
    await tester.tap(find.text('Add to favorites'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Bench Press'), findsOneWidget);
    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();
    expect(find.text('Remove from favorites'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove Bench Press from favorites'));
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet - tap the heart on an exercise'),
        findsOneWidget);
    expect(favorites.saved, isEmpty);
  });
  testWidgets('Saved details remain accessible when the API is unavailable',
      (tester) async {
    final favorites = MemoryFavorites();
    await favorites.save(drill);
    await tester.pumpWidget(GymBenchApp(
      favoritesRepository: favorites,
      repository: DrillRepository(
          client:
              MockClient((_) async => throw http.ClientException('offline'))),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.byTooltip('Favorites'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();
    expect(find.text('Press.'), findsOneWidget);
  });
}
