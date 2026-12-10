import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:gym_bench/models/drill.dart';
import 'package:gym_bench/models/drill_result.dart';
import 'package:gym_bench/providers/drill_provider.dart';
import 'package:gym_bench/providers/favorites_provider.dart';
import 'package:gym_bench/screens/drill_list_screen.dart';
import 'package:gym_bench/services/drill_repository.dart';
import 'package:gym_bench/services/favorites_repository.dart';

class ScriptRepository extends DrillRepository {
  final responses = <Future<DrillResult> Function()>[];
  int calls = 0;
  @override
  Future<DrillResult> fetchResult() => responses[calls++]();
}

class MemoryFavorites implements FavoritesRepository {
  @override
  List<Drill> loadFavorites() => [];

  @override
  Future<void> save(Drill drill) async {}

  @override
  Future<void> remove(String id) async {}
}

Widget _drillListApp(DrillRepository repository) => MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => DrillProvider(repository: repository)..loadDrills(),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(repository: MemoryFavorites()),
        ),
      ],
      child: const MaterialApp(home: DrillListScreen()),
    );

void main() {
  const drill = Drill(id: '1', title: 'Bench press', instructions: ['Press.']);
  for (final empty in [false, true]) {
    testWidgets(
        'Pull-to-refresh works for ${empty ? "empty" : "short"} cached list',
        (tester) async {
      final repository = ScriptRepository()
        ..responses.addAll([
          () async => DrillResult(
              drills: empty ? [] : [drill],
              isFromCache: true,
              savedAt: DateTime(2026, 12, 9, 8)),
          () async => DrillResult(drills: [drill]),
        ]);
      await tester.pumpWidget(_drillListApp(repository));
      await tester.pumpAndSettle();
      expect(find.text("You're offline"), findsOneWidget);
      expect(find.text('Showing your last saved exercises'), findsOneWidget);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(repository.calls, 2);
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text("You're offline"), findsNothing);
    });
  }
  testWidgets('Refresh keeps cards visible and a failure shows warning',
      (tester) async {
    final pending = Completer<DrillResult>();
    final repository = ScriptRepository()
      ..responses.addAll([
        () async => DrillResult(drills: [drill]),
        () => pending.future,
      ]);
    await tester.pumpWidget(_drillListApp(repository));
    await tester.pumpAndSettle();
    final provider =
        tester.element(find.byType(DrillListScreen)).read<DrillProvider>();
    final refresh = provider.loadDrills();
    await tester.pump();
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    pending
        .completeError(const DrillRepositoryException('Server unavailable.'));
    await refresh;
    await tester.pumpAndSettle();
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.textContaining('Showing previously loaded'), findsOneWidget);
  });
  testWidgets('Initial error can recover via pull-to-refresh', (tester) async {
    final repository = ScriptRepository()
      ..responses.addAll([
        () async => throw const DrillRepositoryException('Offline.'),
        () async => DrillResult(drills: [drill]),
      ]);
    await tester.pumpWidget(_drillListApp(repository));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(repository.calls, 2);
    expect(find.text('Bench Press'), findsOneWidget);
  });
}
