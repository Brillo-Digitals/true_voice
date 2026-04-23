import 'practice_notification_model.dart';

class TaskProgressModel {
  const TaskProgressModel({
    required this.date,
    required this.word,
    required this.tasksCompleted,
    required this.currentStep,
    required this.userSentence,
    required this.awareness,
    required this.physicalTasks,
    required this.notifications,
  });

  final DateTime date;
  final String word;
  final List<bool> tasksCompleted;
  final int currentStep;
  final String userSentence;
  final String awareness;
  final List<PhysicalTaskItem> physicalTasks;
  final List<PracticeNotificationItem> notifications;

  bool get isComplete =>
      tasksCompleted.length == 3 && tasksCompleted.every((value) => value);

  TaskProgressModel copyWith({
    DateTime? date,
    String? word,
    List<bool>? tasksCompleted,
    int? currentStep,
    String? userSentence,
    String? awareness,
    List<PhysicalTaskItem>? physicalTasks,
    List<PracticeNotificationItem>? notifications,
  }) {
    return TaskProgressModel(
      date: date ?? this.date,
      word: word ?? this.word,
      tasksCompleted: tasksCompleted ?? this.tasksCompleted,
      currentStep: currentStep ?? this.currentStep,
      userSentence: userSentence ?? this.userSentence,
      awareness: awareness ?? this.awareness,
      physicalTasks: physicalTasks ?? this.physicalTasks,
      notifications: notifications ?? this.notifications,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'word': word,
      'tasksCompleted': tasksCompleted,
      'currentStep': currentStep,
      'userSentence': userSentence,
      'awareness': awareness,
      'physicalTasks': physicalTasks.map((task) => task.toMap()).toList(),
      'notifications': notifications.map((item) => item.toMap()).toList(),
    };
  }

  factory TaskProgressModel.fromMap(Map<dynamic, dynamic> map) {
    return TaskProgressModel(
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      word: map['word'] as String? ?? '',
      tasksCompleted: List<bool>.from(
        map['tasksCompleted'] as List? ?? const [false, false, false],
      ),
      currentStep: (map['currentStep'] as num?)?.toInt() ?? 1,
      userSentence: map['userSentence'] as String? ?? '',
      awareness: map['awareness'] as String? ?? '',
      physicalTasks: ((map['physicalTasks'] as List?) ?? const [])
          .whereType<Map>()
          .map((item) => PhysicalTaskItem.fromMap(item))
          .toList(),
      notifications: ((map['notifications'] as List?) ?? const [])
          .whereType<Map>()
          .map((item) => PracticeNotificationItem.fromMap(item))
          .toList(),
    );
  }

  factory TaskProgressModel.empty(DateTime date) {
    return TaskProgressModel(
      date: date,
      word: '',
      tasksCompleted: const [false, false, false],
      currentStep: 1,
      userSentence: '',
      awareness: '',
      physicalTasks: const [],
      notifications: const [],
    );
  }
}

class PhysicalTaskItem {
  const PhysicalTaskItem({
    required this.id,
    required this.title,
    required this.category,
    required this.done,
  });

  final String id;
  final String title;
  final PhysicalTaskCategory category;
  final bool done;

  PhysicalTaskItem copyWith({
    String? id,
    String? title,
    PhysicalTaskCategory? category,
    bool? done,
  }) {
    return PhysicalTaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      done: done ?? this.done,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category.storageValue,
      'done': done,
    };
  }

  factory PhysicalTaskItem.fromMap(Map<dynamic, dynamic> map) {
    return PhysicalTaskItem(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      category: PhysicalTaskCategoryX.fromStorage(map['category'] as String?),
      done: map['done'] as bool? ?? false,
    );
  }
}

enum PhysicalTaskCategory { speak, grammar, realLife }

extension PhysicalTaskCategoryX on PhysicalTaskCategory {
  String get storageValue {
    return switch (this) {
      PhysicalTaskCategory.speak => 'speak',
      PhysicalTaskCategory.grammar => 'grammar',
      PhysicalTaskCategory.realLife => 'real_life',
    };
  }

  String get label {
    return switch (this) {
      PhysicalTaskCategory.speak => 'Speak',
      PhysicalTaskCategory.grammar => 'Grammar',
      PhysicalTaskCategory.realLife => 'Real-life',
    };
  }

  static PhysicalTaskCategory fromStorage(String? value) {
    final normalized = (value ?? '').toLowerCase().replaceAll('-', '_');
    return switch (normalized) {
      'speak' => PhysicalTaskCategory.speak,
      'grammar' => PhysicalTaskCategory.grammar,
      'reallife' => PhysicalTaskCategory.realLife,
      'real_life' => PhysicalTaskCategory.realLife,
      _ => PhysicalTaskCategory.realLife,
    };
  }
}
