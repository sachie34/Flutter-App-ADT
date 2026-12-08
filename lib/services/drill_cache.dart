import 'dart:convert';
import 'package:hive/hive.dart';
import '../models/drill.dart';

class DrillCacheEntry {
  DrillCacheEntry(this.drills, this.savedAt);
  final List<Drill> drills;
  final DateTime savedAt;
}

class DrillCache {
  DrillCache(this._box);
  static const boxName = 'exercise_cache';
  static const entryKey = 'exercise_list_v1';
  final Box<String> _box;

  DrillCacheEntry? read() {
    try {
      final raw = _box.get(entryKey);
      if (raw == null) return null;
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic> ||
          json['version'] != 1 ||
          json['savedAt'] is! String ||
          json['data'] is! List) {
        return null;
      }
      final savedAt = DateTime.tryParse(json['savedAt'] as String);
      if (savedAt == null) return null;
      final drills = (json['data'] as List).map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Invalid cache');
        }
        return Drill.fromJson(item);
      }).toList(growable: false);
      return DrillCacheEntry(drills, savedAt);
    } catch (_) {
      // Missing, damaged or unreadable cache is handled like an empty cache.
      return null;
    }
  }

  Future<void> save(List<Drill> drills, DateTime savedAt) => _box.put(
      entryKey,
      jsonEncode({
        'version': 1,
        'savedAt': savedAt.toUtc().toIso8601String(),
        'data': drills.map((drill) => drill.toJson()).toList()
      }));
}
