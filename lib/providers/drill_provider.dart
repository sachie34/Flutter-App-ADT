import 'package:flutter/foundation.dart';

import '../models/drill.dart';
import '../services/drill_repository.dart';

class DrillProvider extends ChangeNotifier {
  DrillProvider({required DrillRepository repository})
      : _repository = repository;

  final DrillRepository _repository;
  List<Drill> _drills = const [];
  bool _isLoading = false;
  String? _error;
  bool _disposed = false;

  List<Drill> get drills => List.unmodifiable(_drills);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDrills() async {
    if (_isLoading || _disposed) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _repository.fetchDrills();
      if (!_disposed) _drills = result;
    } on DrillRepositoryException catch (exception) {
      if (!_disposed) _error = exception.message;
    } catch (_) {
      if (!_disposed) _error = 'Could not load exercises. Please retry.';
    } finally {
      _isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
