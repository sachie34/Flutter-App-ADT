import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_bench/models/drill.dart';
import 'package:gym_bench/models/drill_result.dart';
import 'package:gym_bench/providers/drill_provider.dart';
import 'package:gym_bench/services/drill_repository.dart';

class ScriptRepository extends DrillRepository {
  final responses = <Future<DrillResult> Function()>[];
  int calls = 0;
  @override
  Future<DrillResult> fetchResult() => responses[calls++]();
}

void main() {
  const drill = Drill(id: '1', title: 'Bench press', instructions: ['Press.']);
  test(
      'Cached data remains visible during refresh and online success clears status',
      () async {
    final pending = Completer<DrillResult>();
    final savedAt = DateTime.utc(2026, 12, 9);
    final repository = ScriptRepository()
      ..responses.addAll([
        () async => DrillResult(
            drills: [drill],
            isFromCache: true,
            savedAt: savedAt,
            warning: 'offline'),
        () => pending.future,
      ]);
    final provider = DrillProvider(repository: repository);
    addTearDown(provider.dispose);
    await provider.loadDrills();
    expect(provider.isFromCache, isTrue);
    expect(provider.savedAt, savedAt);
    final refresh = provider.loadDrills();
    expect(provider.isLoading, isFalse);
    expect(provider.isRefreshing, isTrue);
    expect(provider.drills.single.id, '1');
    final duplicate = provider.loadDrills();
    expect(repository.calls, 2);
    pending.complete(DrillResult(drills: [drill]));
    await Future.wait([refresh, duplicate]);
    expect(provider.isFromCache, isFalse);
    expect(provider.savedAt, isNull);
    expect(provider.warning, isNull);
    expect(provider.isRefreshing, isFalse);
  });
  test(
      'Failed refresh keeps content and shows warning rather than a blocking error',
      () async {
    final repository = ScriptRepository()
      ..responses.addAll([
        () async => DrillResult(drills: [drill]),
        () async => throw const DrillRepositoryException('Server unavailable.'),
      ]);
    final provider = DrillProvider(repository: repository);
    addTearDown(provider.dispose);
    await provider.loadDrills();
    await provider.loadDrills();
    expect(provider.drills.single.id, '1');
    expect(provider.error, isNull);
    expect(provider.warning, contains('Showing previously loaded'));
    expect(provider.isRefreshing, isFalse);
  });
  test('An empty loaded result still uses refresh state', () async {
    final pending = Completer<DrillResult>();
    final repository = ScriptRepository()
      ..responses.addAll([
        () async => DrillResult(drills: []),
        () => pending.future,
      ]);
    final provider = DrillProvider(repository: repository);
    addTearDown(provider.dispose);
    await provider.loadDrills();
    final refresh = provider.loadDrills();
    expect(provider.isRefreshing, isTrue);
    expect(provider.isLoading, isFalse);
    pending.complete(DrillResult(drills: []));
    await refresh;
  });
}
