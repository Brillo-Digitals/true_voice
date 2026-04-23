enum LearningMode {
  general,
  specific,
}

extension LearningModeX on LearningMode {
  String get storageValue => name;

  String get label => switch (this) {
    LearningMode.general => 'General Learning',
    LearningMode.specific => 'Target a Weakness',
  };

  static LearningMode fromStorage(String? value) {
    return LearningMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => LearningMode.general,
    );
  }
}
