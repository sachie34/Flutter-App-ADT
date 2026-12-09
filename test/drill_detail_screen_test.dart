import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:gym_bench/models/drill.dart';
import 'package:gym_bench/providers/favorites_provider.dart';
import 'package:gym_bench/services/favorites_repository.dart';
import 'package:gym_bench/screens/drill_detail_screen.dart';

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
      instructions: ['Step:1 Set up.', 'Step:2 Press.'],
      targetMuscles: ['pectorals'],
      secondaryMuscles: ['triceps'],
      bodyParts: ['chest'],
      equipments: ['barbell']);
  testWidgets(
      'Details display metadata, instructions and a working favorite toggle',
      (tester) async {
    final repository = MemoryFavorites();
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => FavoritesProvider(repository: repository),
      child: const MaterialApp(home: DrillDetailScreen(drill: drill)),
    ));
    expect(find.text("You're offline"), findsNothing);
    expect(find.text('PECTORALS'), findsOneWidget);
    expect(find.text('EXERCISE DETAILS'), findsNothing);
    expect(find.text('Target muscles: pectorals'), findsOneWidget);
    expect(find.text('Secondary muscles: triceps'), findsOneWidget);
    expect(find.text('Body parts: chest'), findsOneWidget);
    expect(find.text('Equipment: barbell'), findsOneWidget);
    expect(find.text('Set up.'), findsOneWidget);
    expect(find.text('Press.'), findsOneWidget);
    await tester.tap(find.text('Add to favorites'));
    await tester.pumpAndSettle();
    expect(repository.saved.containsKey('1'), isTrue);
    expect(find.text('Remove from favorites'), findsOneWidget);
    await tester.tap(find.text('Remove from favorites'));
    await tester.pumpAndSettle();
    expect(repository.saved, isEmpty);
  });
  testWidgets('Failed writes show a message and allow retry', (tester) async {
    final repository = MemoryFavorites()..fail = true;
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => FavoritesProvider(repository: repository),
      child: const MaterialApp(home: DrillDetailScreen(drill: drill)),
    ));
    expect(find.text("You're offline"), findsNothing);
    await tester.tap(find.text('Add to favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Could not save favorites. Please try again.'),
        findsOneWidget);
    expect(find.text('Add to favorites'), findsOneWidget);
    repository.fail = false;
    await tester.tap(find.text('Add to favorites'));
    await tester.pumpAndSettle();
    expect(repository.saved.containsKey('1'), isTrue);
  });

  testWidgets('Cached exercise details show the offline banner',
      (tester) async {
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => FavoritesProvider(repository: MemoryFavorites()),
      child: const MaterialApp(
        home: DrillDetailScreen(drill: drill, isOffline: true),
      ),
    ));

    expect(find.text("You're offline"), findsOneWidget);
  });
}
