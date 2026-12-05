class Drill {
  const Drill({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  final int id;
  final int userId;
  final String title;
  final String body;

  String get drillNumberLabel => 'Drill #$id';

  String get routineTrackLabel => 'Routine Track $userId';
}
