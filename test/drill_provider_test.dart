import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:gym_bench/providers/drill_provider.dart';
import 'package:gym_bench/services/drill_repository.dart';

void main() {
  test('Loading suppresses overlapping requests then emits success', () async {
    var calls = 0;
    final pending = Completer<http.Response>();
    final provider =
        DrillProvider(repository: DrillRepository(client: MockClient((_) {
      calls++;
      return pending.future;
    })));
    addTearDown(provider.dispose);
    final states = <bool>[];
    provider.addListener(() => states.add(provider.isLoading));
    final loading = provider.loadDrills();
    expect(provider.isLoading, isTrue);
    final duplicate = provider.loadDrills();
    pending.complete(http.Response(
        '{"success":true,"data":[{"exerciseId":"1","name":"Post","instructions":["Body"],"targetMuscles":["pectorals"],"secondaryMuscles":["triceps"],"bodyParts":["chest"],"equipments":["barbell"],"gifUrl":"https://static.exercisedb.dev/media/example.gif"}]}',
        200));
    await loading;
    await duplicate;
    expect(calls, 1);
    expect(states, [true, false]);
    expect(provider.drills.single.title, 'Post');
    expect(provider.error, isNull);
  });

  test('Failure clears on successful retry', () async {
    var calls = 0;
    final provider =
        DrillProvider(repository: DrillRepository(client: MockClient((_) async {
      calls++;
      return calls == 1
          ? http.Response('error', 500)
          : http.Response('{"success":true,"data":[]}', 200);
    })));
    addTearDown(provider.dispose);
    await provider.loadDrills();
    expect(provider.error, isNotNull);
    expect(provider.isLoading, isFalse);
    await provider.loadDrills();
    expect(provider.error, isNull);
    expect(provider.drills, isEmpty);
  });

  test('Completion after disposal does not notify listeners', () async {
    final pending = Completer<http.Response>();
    final provider = DrillProvider(
        repository: DrillRepository(client: MockClient((_) => pending.future)));
    final loading = provider.loadDrills();
    provider.dispose();
    pending.complete(http.Response('{"success":true,"data":[]}', 200));
    await expectLater(loading, completes);
  });
}
