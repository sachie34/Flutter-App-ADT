import 'drill.dart';

class DrillResult {
  DrillResult(
      {required List<Drill> drills,
      this.isFromCache = false,
      this.savedAt,
      this.warning})
      : drills = List.unmodifiable(drills);

  final List<Drill> drills;
  final bool isFromCache;
  final DateTime? savedAt;
  final String? warning;
}
