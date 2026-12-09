import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:gym_bench/services/drill_repository.dart';

void main() {
  test('Fetches and parses real API fields', () async {
    final repository = DrillRepository(client: MockClient((request) async {
      expect(request.url, DrillRepository.endpoint);
      return http.Response(
          '{"success":true,"data":[{"exerciseId":"1","name":"Hello","instructions":["World"],"targetMuscles":["pectorals"],"secondaryMuscles":["triceps"],"bodyParts":["chest"],"equipments":["barbell"],"gifUrl":"https://static.exercisedb.dev/media/example.gif"}]}',
          200);
    }));
    final posts = await repository.fetchDrills();
    expect(posts.single.id, '1');
    expect(posts.single.equipments, ['barbell']);
    expect(posts.single.title, 'Hello');
    expect(posts.single.body, 'World');
  });

  for (final body in [
    'invalid JSON',
    '{}',
    '[1]',
    '{"success":false,"data":[]}',
    '{"success":true,"data":[1]}',
    '{"success":true,"data":[{"exerciseId":1}]}',
    '{"success":true,"data":[{"exerciseId":"1","name":"Test","instructions":[1]}]}'
  ]) {
    test('Rejects malformed response $body', () async {
      final repository = DrillRepository(
          client: MockClient((_) async => http.Response(body, 200)));
      await expectLater(
          repository.fetchDrills(), throwsA(isA<DrillRepositoryException>()));
    });
  }
  test('Accepts an empty response list', () async {
    final repository = DrillRepository(
        client: MockClient(
            (_) async => http.Response('{"success":true,"data":[]}', 200)));
    expect(await repository.fetchDrills(), isEmpty);
  });
  test('Handles API rate limits', () async {
    final repository = DrillRepository(
        client:
            MockClient((_) async => http.Response('Too many requests', 429)));
    await expectLater(
        repository.fetchDrills(),
        throwsA(isA<DrillRepositoryException>()
            .having((e) => e.message, 'message', contains('request limit'))));
  });
  test('Handles server errors', () async {
    final repository = DrillRepository(
        client: MockClient((_) async => http.Response('Error', 503)));
    await expectLater(
        repository.fetchDrills(), throwsA(isA<DrillRepositoryException>()));
  });
  test('Handles connection errors', () async {
    final repository = DrillRepository(
        client: MockClient((_) async => throw http.ClientException('offline')));
    await expectLater(
        repository.fetchDrills(), throwsA(isA<DrillRepositoryException>()));
  });
  test('Handles request timeouts', () async {
    final pending = Completer<http.Response>();
    final repository = DrillRepository(
        client: MockClient((_) => pending.future), timeout: Duration.zero);
    await expectLater(
        repository.fetchDrills(), throwsA(isA<DrillRepositoryException>()));
    pending.complete(http.Response('{"success":true,"data":[]}', 200));
  });
}
