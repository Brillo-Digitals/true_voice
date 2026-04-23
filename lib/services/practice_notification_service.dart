import 'package:true_voice/models/practice_notification_model.dart';
import 'package:true_voice/models/task_progress_model.dart';

class PracticeNotificationService {
  const PracticeNotificationService();

  List<PracticeNotificationItem> generateNotifications({
    required String word,
    required String weakness,
    required int userLevel,
    required int streak,
    required List<PhysicalTaskItem> physicalTasks,
    required String? coachingTip,
  }) {
    final normalizedWord = word.trim();
    if (normalizedWord.isEmpty) {
      return const [];
    }

    final normalizedWeakness = weakness.trim();
    final items = <PracticeNotificationItem>[
      PracticeNotificationItem(
        id: 'weakness_reminder',
        type: PracticeNotificationType.weaknessReminder,
        title: 'Focus point',
        body: normalizedWeakness.isEmpty
            ? 'Use today\'s word slowly and clearly when you practice.'
            : 'Today\'s weakness focus is $normalizedWeakness. Keep it in mind while practicing "$normalizedWord".',
      ),
      PracticeNotificationItem(
        id: 'word_usage_reminder',
        type: PracticeNotificationType.wordUsageReminder,
        title: 'Use the word today',
        body: 'Say "$normalizedWord" in at least one real sentence today.',
      ),
      if (physicalTasks.isNotEmpty)
        PracticeNotificationItem(
          id: 'real_life_task_reminder',
          type: PracticeNotificationType.realLifeTaskReminder,
          title: 'Real practice',
          body: physicalTasks.first.title,
        ),
      PracticeNotificationItem(
        id: 'progress_encouragement',
        type: PracticeNotificationType.progressEncouragement,
        title: 'Keep going',
        body: streak > 0
            ? 'You are on a $streak-day streak. Keep the momentum alive.'
            : 'One focused session today is enough to move forward.',
      ),
      if (coachingTip != null && coachingTip.trim().isNotEmpty)
        PracticeNotificationItem(
          id: 'micro_practice_reminder',
          type: PracticeNotificationType.microPracticeReminder,
          title: 'Micro coaching tip',
          body: coachingTip.trim(),
        ),
    ];

    final level = userLevel.clamp(1, 10);
    final maxCount = level >= 6 ? 3 : 2;
    return items.take(maxCount).toList();
  }
}
