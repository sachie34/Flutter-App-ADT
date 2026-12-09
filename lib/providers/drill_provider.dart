import 'package:flutter/foundation.dart';
import '../models/drill.dart';
import '../services/drill_repository.dart';

class DrillProvider extends ChangeNotifier {
  DrillProvider({required DrillRepository repository})
      : _repository = repository;
  final DrillRepository _repository;
  List<Drill> _drills = const [];
  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _hasLoaded = false;
  bool _isFromCache = false;
  DateTime? _savedAt;
  String? _warning;
  String? _error;
  bool _disposed = false;
  Future<void>? _request;

  List<Drill> get drills => List.unmodifiable(_drills);
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  bool get hasLoaded => _hasLoaded;
  bool get isFromCache => _isFromCache;
  DateTime? get savedAt => _savedAt;
  String? get warning => _warning;
  String? get error => _error;

  Future<void> loadDrills() {
    if (_disposed) return Future.value();
    if (_isLoading || _isRefreshing) return _request ?? Future.value();
    final request = _load();
    _request = request;
    return request;
  }

  Future<void> _load() async {
    _isLoading = !_hasLoaded;
    _isRefreshing = _hasLoaded;
    _error = null;
    _warning = null;
    notifyListeners();
    try {
      final result = await _repository.fetchResult();
      if (_disposed) return;
      _drills = result.drills;
      _isFromCache = result.isFromCache;
      _savedAt = result.savedAt;
      _warning = result.warning;
      _hasLoaded = true;
    } catch (exception) {
      if (_disposed) return;
      final message = exception is DrillRepositoryException
          ? exception.message
          : 'Could not load exercises. Please retry.';
      if (_hasLoaded) {
        _warning = '$message Showing previously loaded exercises.';
      } else {
        _error = '$message No saved exercises are available.';
      }
    } finally {
      _isLoading = false;
      _isRefreshing = false;
      _request = null;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
