import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:gym_bench/models/drill.dart';
import 'package:gym_bench/providers/favorites_provider.dart';
import 'package:gym_bench/services/favorites_repository.dart';

const drill = Drill(
    id: 'exercise-1',
    title: 'Bench press',
    instructions: ['Set up.', 'Press.'],
    targetMuscles: ['pectorals'],
    secondaryMuscles: ['triceps'],
    bodyParts: ['chest'],
    equipments: ['barbell'],
    gifUrl: 'https://static.exercisedb.dev/media/example.gif');

class FailingRepository extends FavoritesRepository {
  FailingRepository(super.box);
  @override
  Future<void> save(Drill drill) async => throw StateError('disk full');
  @override
  Future<void> remove(String id) async => throw StateError('disk full');
}

class DelayedRepository extends FavoritesRepository {
  DelayedRepository(super.box);
  final pending = Completer<void>();
  int calls = 0;
  @override
  Future<void> save(Drill drill) async {
    calls++;
    await pending.future;
    await super.save(drill);
  }
}

void main() {
  late Directory directory;
  late Box<String> box;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('gymbench-favorites-');
    Hive.init(directory.path);
    box = await Hive.openBox<String>('favorites');
  });
  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test('Exercise serialization preserves all detail fields', () {
    expect(Drill.fromJson(drill.toJson()).toJson(), drill.toJson());
  });
  test('Favorites survive closing and reopening Hive and can be removed',
      () async {
    final provider = FavoritesProvider(repository: FavoritesRepository(box));
    await provider.toggleFavorite(drill);
    expect(provider.isFavorite(drill.id), isTrue);
    provider.dispose();
    await box.close();
    box = await Hive.openBox<String>('favorites');
    final restored = FavoritesProvider(repository: FavoritesRepository(box));
    addTearDown(restored.dispose);
    expect(restored.favorites.single.toJson(), drill.toJson());
    await restored.toggleFavorite(drill);
    expect(restored.favorites, isEmpty);
    await box.close();
    box = await Hive.openBox<String>('favorites');
    expect(FavoritesRepository(box).loadFavorites(), isEmpty);
  });
  test('A malformed record does not hide valid favorites', () async {
    final repository = FavoritesRepository(box);
    await repository.save(drill);
    await box.put('broken', 'invalid JSON');
    expect(repository.loadFavorites().single.id, drill.id);
  });
  test('Failed saves keep state unchanged and expose an error', () async {
    final provider = FavoritesProvider(repository: FailingRepository(box));
    addTearDown(provider.dispose);
    await provider.toggleFavorite(drill);
    expect(provider.isFavorite(drill.id), isFalse);
    expect(provider.isSaving(drill.id), isFalse);
    expect(provider.error, contains('Could not save'));
  });
  test('Failed removals keep an existing favorite', () async {
    await FavoritesRepository(box).save(drill);
    final provider = FavoritesProvider(repository: FailingRepository(box));
    addTearDown(provider.dispose);
    await provider.toggleFavorite(drill);
    expect(provider.isFavorite(drill.id), isTrue);
    expect(provider.error, isNotNull);
  });
  test('Overlapping toggles are ignored and disposal during save is safe',
      () async {
    final repository = DelayedRepository(box);
    final provider = FavoritesProvider(repository: repository);
    final saving = provider.toggleFavorite(drill);
    expect(provider.isSaving(drill.id), isTrue);
    await provider.toggleFavorite(drill);
    expect(repository.calls, 1);
    provider.dispose();
    repository.pending.complete();
    await saving;
    expect(repository.loadFavorites().single.id, drill.id);
  });
}
