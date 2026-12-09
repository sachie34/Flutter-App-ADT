import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/drill.dart';
import '../models/drill_result.dart';
import 'drill_cache.dart';

class DrillRepositoryException implements Exception {
  const DrillRepositoryException(this.message);
  final String message;

  @override
  String toString() => message;
}

class DrillRepository {
  DrillRepository(
      {http.Client? client,
      DrillCache? cache,
      DateTime Function()? now,
      this.timeout = const Duration(seconds: 10)})
      : _client = client,
        _cache = cache,
        _now = now ?? DateTime.now;

  final http.Client? _client;
  final Duration timeout;
  final DrillCache? _cache;
  final DateTime Function() _now;
  static final Uri endpoint =
      Uri.parse('https://oss.exercisedb.dev/api/v1/exercises?limit=20');

  // Preserve the list-only interface for existing callers.
  Future<List<Drill>> fetchDrills() async => (await fetchResult()).drills;

  Future<DrillResult> fetchResult() async {
    late final List<Drill> drills;
    try {
      drills = await _fetchRemote();
    } on DrillRepositoryException catch (error) {
      final cached = _cache?.read();
      if (cached == null) rethrow;
      return DrillResult(
          drills: cached.drills,
          isFromCache: true,
          savedAt: cached.savedAt,
          warning: error.message);
    }
    if (_cache == null) return DrillResult(drills: drills);
    final savedAt = _now().toUtc();
    try {
      await _cache.save(drills, savedAt);
      return DrillResult(drills: drills, savedAt: savedAt);
    } catch (_) {
      return DrillResult(
          drills: drills,
          warning: 'Exercises loaded, but could not be saved for offline use.');
    }
  }

  Future<List<Drill>> _fetchRemote() async {
    final client = _client ?? http.Client();
    try {
      final response = await client.get(endpoint).timeout(timeout);
      if (response.statusCode == 429) {
        throw const DrillRepositoryException(
            'ExerciseDB is busy or its request limit was reached. Wait a moment and retry.');
      }
      if (response.statusCode != 200) {
        throw const DrillRepositoryException(
            'The server could not load exercises. Please retry.');
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic> ||
          decoded['success'] != true ||
          decoded['data'] is! List) {
        throw const FormatException('Expected a list of exercises.');
      }
      return (decoded['data'] as List).map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Invalid exercise data.');
        }
        return Drill.fromJson(item);
      }).toList(growable: false);
    } on TimeoutException {
      throw const DrillRepositoryException(
          'The request timed out. Please retry.');
    } on FormatException {
      throw const DrillRepositoryException(
          'The server returned invalid exercise data. Please retry.');
    } on http.ClientException {
      throw const DrillRepositoryException(
          'Could not connect. Check your internet connection and retry.');
    } finally {
      // An injected client belongs to its caller; close only our own client.
      if (_client == null) client.close();
    }
  }
}
