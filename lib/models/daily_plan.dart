class DailyPlan {
  const DailyPlan({
    required this.day,
    required this.word,
    required this.meaning,
    required this.example,
    required this.pronunciationTip,
    required this.tasks,
    required this.phonetics,
  });

  final int day;
  final String word;
  final String meaning;
  final String example;
  final String pronunciationTip;
  final List<String> tasks;
  final List<String> phonetics;

  Map<String, dynamic> toMap() {
    return {
      'day': day,
      'word': word,
      'meaning': meaning,
      'example': example,
      'pronunciationTip': pronunciationTip,
      'tasks': tasks,
      'phonetics': phonetics,
    };
  }

  factory DailyPlan.fromMap(Map<dynamic, dynamic> map) {
    return DailyPlan(
      day: (map['day'] as num?)?.toInt() ?? 1,
      word: map['word'] as String? ?? 'Vivid',
      meaning: map['meaning'] as String? ?? '',
      example: map['example'] as String? ?? '',
      pronunciationTip: map['pronunciationTip'] as String? ?? '',
      tasks: List<String>.from(map['tasks'] as List? ?? const []),
      phonetics: List<String>.from(map['phonetics'] as List? ?? const []),
    );
  }
}
