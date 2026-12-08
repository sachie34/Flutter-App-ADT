import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:gym_bench/models/drill.dart';
import 'package:gym_bench/services/drill_cache.dart';
import 'package:gym_bench/services/drill_repository.dart';

const drill = Drill(
    id: '1',
    title: 'Bench press',
    instructions: ['Press.'],
    targetMuscles: ['pectorals'],
    equipments: ['barbell']);
final savedAt = DateTime.utc(2026, 12, 9, 8);
String response(List<Drill> drills) => jsonEncode(
    {'success': true, 'data': drills.map((d) => d.toJson()).toList()});

void main() {
  late Directory directory;
  late Box<String> box;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('gymbench-cache-');
    Hive.init(directory.path);
    box = await Hive.openBox<String>(DrillCache.boxName);
  });
  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });
  test(
      'Online fetch persists complete exercises and timestamp across reopening',
      () async {
    final repository = DrillRepository(
        cache: DrillCache(box),
        now: () => savedAt,
        client: MockClient((_) async => http.Response(response([drill]), 200)));
    final online = await repository.fetchResult();
    expect(online.isFromCache, isFalse);
    expect(online.savedAt, savedAt);
    await box.close();
    box = await Hive.openBox<String>(DrillCache.boxName);
    final offline = await DrillRepository(
            cache: DrillCache(box),
            client:
                MockClient((_) async => throw http.ClientException('offline')))
        .fetchResult();
    expect(offline.isFromCache, isTrue);
    expect(offline.savedAt, savedAt);
    expect(offline.drills.single.toJson(), drill.toJson());
    expect(offline.warning, isNotNull);
  });
  for (final failure in ['server', 'malformed', 'rate limit', 'timeout']) {
    test('Falls back to saved exercises after $failure', () async {
      await DrillCache(box).save([drill], savedAt);
      final repository = DrillRepository(
          cache: DrillCache(box),
          client: MockClient((_) async {
            if (failure == 'timeout') throw const FormatException('unused');
            return http.Response(
                failure == 'malformed' ? 'invalid JSON' : 'error',
                failure == 'server'
                    ? 503
                    : failure == 'rate limit'
                        ? 429
                        : 200);
          }));
      if (failure == 'timeout') {
        final result = await DrillRepository(
            cache: DrillCache(box),
            timeout: Duration.zero,
            client: MockClient((_) async {
              await Future<void>.delayed(const Duration(milliseconds: 10));
              return http.Response(response([]), 200);
            })).fetchResult();
        expect(result.isFromCache, isTrue);
      } else {
        expect((await repository.fetchResult()).isFromCache, isTrue);
      }
      expect(DrillCache(box).read()!.drills.single.id, drill.id);
    });
  }
  test('Offline without saved data reports a recoverable error', () async {
    await expectLater(
        DrillRepository(
                cache: DrillCache(box),
                client: MockClient(
                    (_) async => throw http.ClientException('offline')))
            .fetchResult(),
        throwsA(isA<DrillRepositoryException>()));
  });
  for (final damaged in [
    'bad JSON',
    '{}',
    '{"version":1,"savedAt":"bad date","data":[]}',
    '{"version":1,"savedAt":"2026-12-09T08:00:00Z","data":[1]}'
  ]) {
    test('Damaged cache is ignored: $damaged', () async {
      await box.put(DrillCache.entryKey, damaged);
      expect(DrillCache(box).read(), isNull);
      await expectLater(
          DrillRepository(
                  cache: DrillCache(box),
                  client: MockClient(
                      (_) async => throw http.ClientException('offline')))
              .fetchResult(),
          throwsA(isA<DrillRepositoryException>()));
      final result = await DrillRepository(
              cache: DrillCache(box),
              client: MockClient(
                  (_) async => http.Response(response([drill]), 200)))
          .fetchResult();
      expect(result.isFromCache, isFalse);
      expect(DrillCache(box).read()!.drills.single.id, drill.id);
    });
  }
  test(
      'Successful empty response replaces the old list and remains valid offline',
      () async {
    await DrillCache(box).save([drill], savedAt);
    await DrillRepository(
            cache: DrillCache(box),
            client: MockClient((_) async => http.Response(response([]), 200)))
        .fetchResult();
    final cached = await DrillRepository(
            cache: DrillCache(box),
            client:
                MockClient((_) async => throw http.ClientException('offline')))
        .fetchResult();
    expect(cached.drills, isEmpty);
    expect(cached.isFromCache, isTrue);
  });
  test('Cache write failure preserves freshly fetched exercises and warns',
      () async {
    final cache = DrillCache(box);
    await box.close();
    final result = await DrillRepository(
            cache: cache,
            client:
                MockClient((_) async => http.Response(response([drill]), 200)))
        .fetchResult();
    expect(result.drills.single.id, drill.id);
    expect(result.isFromCache, isFalse);
    expect(result.savedAt, isNull);
    expect(result.warning, contains('could not be saved'));
  });
}
