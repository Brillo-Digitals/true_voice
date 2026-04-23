enum PracticeNotificationType {
  weaknessReminder,
  wordUsageReminder,
  realLifeTaskReminder,
  progressEncouragement,
  microPracticeReminder,
}

class PracticeNotificationItem {
  const PracticeNotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
  });

  final String id;
  final PracticeNotificationType type;
  final String title;
  final String body;

  Map<String, dynamic> toMap() {
    return {'id': id, 'type': type.storageValue, 'title': title, 'body': body};
  }

  factory PracticeNotificationItem.fromMap(Map<dynamic, dynamic> map) {
    return PracticeNotificationItem(
      id: map['id'] as String? ?? '',
      type: PracticeNotificationTypeX.fromStorage(map['type'] as String?),
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
    );
  }
}

extension PracticeNotificationTypeX on PracticeNotificationType {
  String get storageValue {
    return switch (this) {
      PracticeNotificationType.weaknessReminder => 'weakness_reminder',
      PracticeNotificationType.wordUsageReminder => 'word_usage_reminder',
      PracticeNotificationType.realLifeTaskReminder =>
        'real_life_task_reminder',
      PracticeNotificationType.progressEncouragement =>
        'progress_encouragement',
      PracticeNotificationType.microPracticeReminder =>
        'micro_practice_reminder',
    };
  }

  String get label {
    return switch (this) {
      PracticeNotificationType.weaknessReminder => 'Weakness reminder',
      PracticeNotificationType.wordUsageReminder => 'Word usage reminder',
      PracticeNotificationType.realLifeTaskReminder => 'Real-life reminder',
      PracticeNotificationType.progressEncouragement =>
        'Progress encouragement',
      PracticeNotificationType.microPracticeReminder =>
        'Micro practice reminder',
    };
  }

  static PracticeNotificationType fromStorage(String? value) {
    return switch ((value ?? '').toLowerCase()) {
      'weakness_reminder' => PracticeNotificationType.weaknessReminder,
      'word_usage_reminder' => PracticeNotificationType.wordUsageReminder,
      'real_life_task_reminder' =>
        PracticeNotificationType.realLifeTaskReminder,
      'progress_encouragement' =>
        PracticeNotificationType.progressEncouragement,
      'micro_practice_reminder' =>
        PracticeNotificationType.microPracticeReminder,
      _ => PracticeNotificationType.progressEncouragement,
    };
  }
}
