class Drill {
  const Drill({
    required this.id,
    required this.title,
    required this.instructions,
    this.targetMuscles = const [],
    this.secondaryMuscles = const [],
    this.bodyParts = const [],
    this.equipments = const [],
    this.gifUrl,
  });

  factory Drill.fromJson(Map<String, dynamic> json) {
    final id = json['exerciseId'];
    final name = json['name'];
    final gifUrl = json['gifUrl'];
    if (id is! String ||
        id.trim().isEmpty ||
        name is! String ||
        name.trim().isEmpty ||
        (gifUrl != null && gifUrl is! String)) {
      throw const FormatException('Invalid exercise data.');
    }
    List<String> strings(String key) {
      final value = json[key];
      if (value is! List || value.any((item) => item is! String)) {
        throw FormatException('Invalid exercise field: $key');
      }
      return List<String>.unmodifiable(value.cast<String>());
    }

    return Drill(
      id: id,
      title: name,
      instructions: strings('instructions'),
      targetMuscles: strings('targetMuscles'),
      secondaryMuscles: strings('secondaryMuscles'),
      bodyParts: strings('bodyParts'),
      equipments: strings('equipments'),
      gifUrl: gifUrl as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'exerciseId': id,
        'name': title,
        'instructions': instructions,
        'targetMuscles': targetMuscles,
        'secondaryMuscles': secondaryMuscles,
        'bodyParts': bodyParts,
        'equipments': equipments,
        'gifUrl': gifUrl,
      };

  final String id;
  final String title;
  final List<String> instructions;
  final List<String> targetMuscles;
  final List<String> secondaryMuscles;
  final List<String> bodyParts;
  final List<String> equipments;
  final String? gifUrl;

  String get body => displayInstructions.join('\n');
  List<String> get displayInstructions => List.unmodifiable(
        instructions.map(
          (instruction) => instruction.replaceFirst(
            RegExp(
              r'^\s*step\s*[:.]?\s*\d+\s*[:.)-]?\s*',
              caseSensitive: false,
            ),
            '',
          ),
        ),
      );
  String get displayTitle => title.replaceAllMapped(
        RegExp(r'\b[a-z]'),
        (match) => match.group(0)!.toUpperCase(),
      );
  String get targetMusclesLabel =>
      targetMuscles.isEmpty ? 'Muscle not specified' : targetMuscles.join(', ');
  String get equipmentLabel =>
      equipments.isEmpty ? 'Equipment not specified' : equipments.join(', ');

  // Keep the Day 1 card compatible until the exercise card is integrated.
  String get drillNumberLabel => targetMusclesLabel;
  String get routineTrackLabel => equipmentLabel;
}
