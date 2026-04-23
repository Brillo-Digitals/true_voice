enum LearningLevel { beginner, intermediate, expert }

extension LearningLevelX on LearningLevel {
  String get storageValue => name;

  String get label => switch (this) {
    LearningLevel.beginner => 'Beginner',
    LearningLevel.intermediate => 'Intermediate',
    LearningLevel.expert => 'Expert',
  };

  static LearningLevel fromStorage(String? value) {
    return LearningLevel.values.firstWhere(
      (level) => level.name == value,
      orElse: () => LearningLevel.beginner,
    );
  }
}
