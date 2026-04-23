import 'learning_mode.dart';
import 'learning_level.dart';

class UserModel {
  const UserModel({
    required this.name,
    required this.mode,
    required this.learningLevel,
    required this.weaknessInput,
    required this.streak,
    required this.bestStreak,
    required this.startDate,
    this.reminderTime = '8:00 AM',
    this.dailyNotifications = true,
  });

  final String name;
  final LearningMode mode;
  final LearningLevel learningLevel;
  final String weaknessInput;
  final int streak;
  final int bestStreak;
  final DateTime startDate;
  final String reminderTime;
  final bool dailyNotifications;

  UserModel copyWith({
    String? name,
    LearningMode? mode,
    LearningLevel? learningLevel,
    String? weaknessInput,
    int? streak,
    int? bestStreak,
    DateTime? startDate,
    String? reminderTime,
    bool? dailyNotifications,
  }) {
    return UserModel(
      name: name ?? this.name,
      mode: mode ?? this.mode,
      learningLevel: learningLevel ?? this.learningLevel,
      weaknessInput: weaknessInput ?? this.weaknessInput,
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      startDate: startDate ?? this.startDate,
      reminderTime: reminderTime ?? this.reminderTime,
      dailyNotifications: dailyNotifications ?? this.dailyNotifications,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'mode': mode.storageValue,
      'learningLevel': learningLevel.storageValue,
      'weaknessInput': weaknessInput,
      'streak': streak,
      'bestStreak': bestStreak,
      'startDate': startDate.toIso8601String(),
      'reminderTime': reminderTime,
      'dailyNotifications': dailyNotifications,
    };
  }

  factory UserModel.fromMap(Map<dynamic, dynamic> map) {
    return UserModel(
      name: map['name'] as String? ?? 'User',
      mode: LearningModeX.fromStorage(map['mode'] as String?),
      learningLevel: LearningLevelX.fromStorage(
        map['learningLevel'] as String?,
      ),
      weaknessInput: map['weaknessInput'] as String? ?? '',
      streak: (map['streak'] as num?)?.toInt() ?? 0,
      bestStreak:
          (map['bestStreak'] as num?)?.toInt() ??
          (map['streak'] as num?)?.toInt() ??
          0,
      startDate:
          DateTime.tryParse(map['startDate'] as String? ?? '') ??
          DateTime.now(),
      reminderTime: map['reminderTime'] as String? ?? '8:00 AM',
      dailyNotifications: map['dailyNotifications'] as bool? ?? true,
    );
  }
}
