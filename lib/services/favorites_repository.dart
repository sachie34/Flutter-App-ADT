import 'dart:convert';

import 'package:hive/hive.dart';

import '../models/drill.dart';

class FavoritesRepository {
  FavoritesRepository(this._box);
  static const boxName = 'favorites';
  final Box<String> _box;

  List<Drill> loadFavorites() {
    final favorites = <Drill>[];
    for (final value in _box.values) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is Map<String, dynamic>) {
          favorites.add(Drill.fromJson(decoded));
        }
      } on FormatException {
        // A damaged record must not prevent other favorites from opening.
        continue;
      }
    }
    return favorites;
  }

  Future<void> save(Drill drill) =>
      _box.put(drill.id, jsonEncode(drill.toJson()));
  Future<void> remove(String id) => _box.delete(id);
}
