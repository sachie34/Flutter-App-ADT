import 'package:flutter/foundation.dart';

import '../models/drill.dart';
import '../services/favorites_repository.dart';

class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider({required FavoritesRepository repository})
      : _repository = repository {
    _favorites = {
      for (final drill in repository.loadFavorites()) drill.id: drill
    };
  }

  final FavoritesRepository _repository;
  late final Map<String, Drill> _favorites;
  final Set<String> _saving = {};
  String? _error;
  bool _disposed = false;

  List<Drill> get favorites => List.unmodifiable(_favorites.values);
  String? get error => _error;
  bool isFavorite(String id) => _favorites.containsKey(id);
  bool isSaving(String id) => _saving.contains(id);

  Future<void> toggleFavorite(Drill drill) async {
    if (_disposed || isSaving(drill.id)) return;
    _saving.add(drill.id);
    _error = null;
    notifyListeners();
    try {
      if (isFavorite(drill.id)) {
        await _repository.remove(drill.id);
        if (!_disposed) _favorites.remove(drill.id);
      } else {
        await _repository.save(drill);
        if (!_disposed) _favorites[drill.id] = drill;
      }
    } catch (_) {
      if (!_disposed) _error = 'Could not save favorites. Please try again.';
    } finally {
      _saving.remove(drill.id);
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
