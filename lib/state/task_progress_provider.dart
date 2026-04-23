import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:true_voice/models/daily_plan.dart';
import 'package:true_voice/models/feedback_model.dart';
import 'package:true_voice/models/learning_level.dart';
import 'package:true_voice/models/learning_mode.dart';
import 'package:true_voice/models/plan_model.dart';
import 'package:true_voice/models/task_progress_model.dart';
import 'package:true_voice/models/user_model.dart';
import 'package:true_voice/services/ai_service.dart';
import 'package:true_voice/services/app_repository.dart';
import 'package:true_voice/services/physical_task_service.dart';
import 'package:true_voice/services/practice_notification_service.dart';
import 'package:true_voice/services/notification_scheduler_service.dart';

enum AwarenessLevel { yes, somewhat, notYet }

enum AppRequestStatus { idle, loading, success, error }

final appRepositoryProvider = Provider<AppRepository>((ref) {
  return AppRepository.instance;
});

final aiServiceProvider = Provider<AiService>((ref) {
  const modelsCsv = String.fromEnvironment(
    'AI_MODELS',
    defaultValue:
        'openai/gpt-4o-mini,openai/gpt-oss-120b:free,nvidia/nemotron-3-super-120b-a12b:free',
  );

  final configuredModels = modelsCsv
      .split(',')
      .map((model) => model.trim())
      .where((model) => model.isNotEmpty)
      .toList();

  return AiService(
    baseUrl: const String.fromEnvironment(
      'AI_BASE_URL',
      defaultValue: 'https://openrouter.ai/api/v1/chat/completions',
    ),
    apiKey: const String.fromEnvironment(
      'OPENROUTER_API_KEY',
      defaultValue: String.fromEnvironment('AI_API_KEY'),
    ),
    models: configuredModels,
    siteUrl: const String.fromEnvironment('OPENROUTER_SITE_URL'),
    appName: const String.fromEnvironment(
      'OPENROUTER_APP_NAME',
      defaultValue: 'True Voice',
    ),
  );
});

final physicalTaskServiceProvider = Provider<PhysicalTaskService>((ref) {
  return const PhysicalTaskService();
});

final practiceNotificationServiceProvider =
    Provider<PracticeNotificationService>((ref) {
      return const PracticeNotificationService();
    });

final notificationSchedulerServiceProvider =
    Provider<NotificationSchedulerService>((ref) {
      return NotificationSchedulerService.instance;
    });

class AppState {
  const AppState({
    required this.selectedMode,
    required this.weaknessInput,
    required this.currentPlan,
    required this.currentDayIndex,
    required this.streak,
    required this.taskProgress,
    required this.completedDates,
    required this.planStatus,
    required this.feedbackStatus,
    required this.userSentence,
    required this.user,
    required this.feedback,
    required this.errorMessage,
  });

  final LearningMode selectedMode;
  final String weaknessInput;
  final PlanModel? currentPlan;
  final int currentDayIndex;
  final int streak;
  final TaskProgressModel taskProgress;
  final Set<String> completedDates;
  final AppRequestStatus planStatus;
  final AppRequestStatus feedbackStatus;
  final String userSentence;
  final UserModel user;
  final FeedbackModel? feedback;
  final String? errorMessage;

  bool get hasPlan => currentPlan != null;
  bool get isPlanLoading => planStatus == AppRequestStatus.loading;
  bool get isFeedbackLoading => feedbackStatus == AppRequestStatus.loading;
  DailyPlan? get currentDay => currentPlan?.dayAt(currentDayIndex);
  bool get todayComplete => taskProgress.isComplete;
  int get physicalTasksDone =>
      taskProgress.physicalTasks.where((task) => task.done).length;
  int get physicalTasksTotal => taskProgress.physicalTasks.length;
  int get notificationCount => taskProgress.notifications.length;

  AppState copyWith({
    LearningMode? selectedMode,
    String? weaknessInput,
    PlanModel? currentPlan,
    int? currentDayIndex,
    int? streak,
    TaskProgressModel? taskProgress,
    Set<String>? completedDates,
    AppRequestStatus? planStatus,
    AppRequestStatus? feedbackStatus,
    String? userSentence,
    UserModel? user,
    FeedbackModel? feedback,
    String? errorMessage,
    bool clearFeedback = false,
    bool clearErrorMessage = false,
  }) {
    return AppState(
      selectedMode: selectedMode ?? this.selectedMode,
      weaknessInput: weaknessInput ?? this.weaknessInput,
      currentPlan: currentPlan ?? this.currentPlan,
      currentDayIndex: currentDayIndex ?? this.currentDayIndex,
      streak: streak ?? this.streak,
      taskProgress: taskProgress ?? this.taskProgress,
      completedDates: completedDates ?? this.completedDates,
      planStatus: planStatus ?? this.planStatus,
      feedbackStatus: feedbackStatus ?? this.feedbackStatus,
      userSentence: userSentence ?? this.userSentence,
      user: user ?? this.user,
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }
}

class AppController extends StateNotifier<AppState> {
  AppController({
    required this.repository,
    required this.aiService,
    required this.physicalTaskService,
    required this.practiceNotificationService,
    required this.notificationSchedulerService,
  }) : super(_initialState(repository)) {
    _syncFromStorage();
  }

  final AppRepository repository;
  final AiService aiService;
  final PhysicalTaskService physicalTaskService;
  final PracticeNotificationService practiceNotificationService;
  final NotificationSchedulerService notificationSchedulerService;
  Timer? _weaknessWriteTimer;

  static AppState _initialState(AppRepository repository) {
    final user = repository.loadUser();
    final plan = repository.loadPlan();
    final today = DateTime.now();
    final progress = repository.loadTaskProgress(today);
    final completedDates = repository.completedDateKeys();
    final currentDayIndex = _calculateCurrentDayIndex(
      startDate: user.startDate,
      duration: plan?.duration ?? 7,
    );

    return AppState(
      selectedMode: user.mode,
      weaknessInput: user.weaknessInput,
      currentPlan: plan,
      currentDayIndex: currentDayIndex,
      streak: user.streak,
      taskProgress: progress,
      completedDates: completedDates,
      planStatus: AppRequestStatus.idle,
      feedbackStatus: AppRequestStatus.idle,
      userSentence: progress.userSentence,
      user: user,
      feedback: repository.loadFeedback(today),
      errorMessage: null,
    );
  }

  void _syncFromStorage() {
    final user = repository.loadUser();
    final plan = repository.loadPlan();
    final today = DateTime.now();
    final progress = repository.loadTaskProgress(today);
    final ensured = _ensureDailyPracticeContent(
      progress,
      plan: plan,
      user: user,
    );

    if (!identical(ensured, progress)) {
      unawaited(repository.saveTaskProgress(ensured));
    }

    state = state.copyWith(
      selectedMode: user.mode,
      weaknessInput: user.weaknessInput,
      currentPlan: plan,
      currentDayIndex: _calculateCurrentDayIndex(
        startDate: user.startDate,
        duration: plan?.duration ?? 7,
      ),
      streak: user.streak,
      taskProgress: ensured,
      completedDates: repository.completedDateKeys(),
      userSentence: ensured.userSentence,
      user: user,
      feedback: repository.loadFeedback(today),
      errorMessage: null,
    );

    unawaited(
      notificationSchedulerService.rescheduleForState(
        user: state.user,
        plan: state.currentPlan,
        progress: state.taskProgress,
      ),
    );
  }

  static int _calculateCurrentDayIndex({
    required DateTime startDate,
    required int duration,
  }) {
    final today = DateTime.now();
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final days = today.difference(start).inDays;
    if (days < 0 || duration <= 1) {
      return 0;
    }
    return days.clamp(0, duration - 1);
  }

  Future<void> setSelectedMode(LearningMode mode) async {
    if (state.selectedMode == mode) {
      return;
    }
    final updatedUser = state.user.copyWith(mode: mode);
    state = state.copyWith(selectedMode: mode, user: updatedUser);
    await repository.saveUser(updatedUser);
  }

  Future<void> setLearningLevel(LearningLevel level) async {
    if (state.user.learningLevel == level) {
      return;
    }
    final updatedUser = state.user.copyWith(learningLevel: level);
    state = state.copyWith(user: updatedUser);
    await repository.saveUser(updatedUser);
  }

  Future<void> setWeaknessInput(String value) async {
    final trimmed = value;
    if (state.weaknessInput == trimmed) {
      return;
    }
    state = state.copyWith(weaknessInput: trimmed);
    _weaknessWriteTimer?.cancel();
    _weaknessWriteTimer = Timer(const Duration(milliseconds: 350), () async {
      final updatedUser = state.user.copyWith(weaknessInput: trimmed);
      await repository.saveUser(updatedUser);
      if (state.weaknessInput == trimmed) {
        state = state.copyWith(user: updatedUser);
      }
    });
  }

  Future<void> generatePlan() async {
    if (state.isPlanLoading) {
      return;
    }
    state = state.copyWith(
      planStatus: AppRequestStatus.loading,
      clearErrorMessage: true,
    );

    try {
      final plan = await aiService.generateChallengePlan(
        mode: state.selectedMode,
        learningLevel: state.user.learningLevel,
        weaknessInput: state.weaknessInput,
      );
      final user = state.user.copyWith(
        name: state.user.name,
        mode: state.selectedMode,
        learningLevel: state.user.learningLevel,
        weaknessInput: state.weaknessInput,
        streak: 0,
        bestStreak: state.user.bestStreak,
        startDate: state.user.startDate,
      );
      final today = DateTime.now();
      final taskProgress = _ensureDailyPracticeContent(
        TaskProgressModel.empty(today),
        plan: plan,
        user: user,
      );

      await repository.savePlan(plan);
      await repository.saveUser(user);
      await repository.saveTaskProgress(taskProgress);
      unawaited(
        notificationSchedulerService.rescheduleForState(
          user: user,
          plan: plan,
          progress: taskProgress,
        ),
      );

      state = state.copyWith(
        currentPlan: plan,
        currentDayIndex: 0,
        streak: 0,
        taskProgress: taskProgress,
        completedDates: repository.completedDateKeys(),
        planStatus: AppRequestStatus.success,
        feedbackStatus: AppRequestStatus.idle,
        userSentence: '',
        user: user,
        clearFeedback: true,
        clearErrorMessage: true,
      );
    } catch (_) {
      state = state.copyWith(
        planStatus: AppRequestStatus.error,
        errorMessage:
            'Could not generate your plan. Check your connection and try again.',
      );
    }
  }

  void markTaskOneComplete() {
    final completed = [...state.taskProgress.tasksCompleted];
    completed[0] = true;
    final updated = state.taskProgress.copyWith(
      currentStep: 2,
      tasksCompleted: completed,
    );
    state = state.copyWith(taskProgress: updated);
    unawaited(repository.saveTaskProgress(updated));
  }

  Future<void> setUserSentence(String sentence) async {
    if (state.taskProgress.userSentence == sentence) {
      return;
    }
    final updated = state.taskProgress.copyWith(userSentence: sentence);
    state = state.copyWith(taskProgress: updated, userSentence: sentence);
    await repository.saveTaskProgress(updated);
  }

  Future<void> submitSentence(String sentence) async {
    final completed = [...state.taskProgress.tasksCompleted];
    completed[1] = true;
    final updated = state.taskProgress.copyWith(
      currentStep: 3,
      tasksCompleted: completed,
      userSentence: sentence,
    );
    state = state.copyWith(taskProgress: updated, userSentence: sentence);
    await repository.saveTaskProgress(updated);
  }

  Future<void> goToTaskStep(int step) async {
    final safeStep = step.clamp(1, 3);
    if (safeStep == state.taskProgress.currentStep) {
      return;
    }

    final completed = [...state.taskProgress.tasksCompleted];
    if (safeStep <= 2) {
      completed[2] = false;
    }
    if (safeStep <= 1) {
      completed[1] = false;
    }

    final updated = state.taskProgress.copyWith(
      currentStep: safeStep,
      tasksCompleted: completed,
    );

    state = state.copyWith(taskProgress: updated);
    await repository.saveTaskProgress(updated);
  }

  Future<void> togglePhysicalTask(String taskId) async {
    final updatedTasks = state.taskProgress.physicalTasks
        .map(
          (task) => task.id == taskId ? task.copyWith(done: !task.done) : task,
        )
        .toList();

    final updated = state.taskProgress.copyWith(physicalTasks: updatedTasks);
    state = state.copyWith(taskProgress: updated);
    await repository.saveTaskProgress(updated);
  }

  Future<void> submitAwareness(AwarenessLevel awareness) async {
    final completed = [...state.taskProgress.tasksCompleted];
    completed[2] = true;
    final updated = state.taskProgress.copyWith(
      tasksCompleted: completed,
      awareness: awareness.name,
    );
    await repository.saveTaskProgress(updated);

    final today = DateTime.now();
    final completedDates = {
      ...state.completedDates,
      AppRepository.dateKey(today),
    };
    final streak = repository.computeStreak();
    final updatedUser = state.user.copyWith(
      streak: streak,
      bestStreak: streak > state.user.bestStreak
          ? streak
          : state.user.bestStreak,
    );
    await repository.saveUser(updatedUser);

    state = state.copyWith(
      taskProgress: updated,
      completedDates: completedDates,
      streak: streak,
      user: updatedUser,
    );

    unawaited(
      notificationSchedulerService.rescheduleForState(
        user: updatedUser,
        plan: state.currentPlan,
        progress: updated,
      ),
    );
  }

  Future<void> generateFeedback() async {
    if (state.isFeedbackLoading) {
      return;
    }
    state = state.copyWith(
      feedbackStatus: AppRequestStatus.loading,
      clearErrorMessage: true,
    );

    try {
      final todayWord = state.currentDay?.word ?? '';
      final result = await aiService.generateFeedback(
        sentence: state.userSentence,
        weakness: state.weaknessInput,
        todayWord: todayWord,
        learningMode: state.selectedMode,
        learningLevel: state.user.learningLevel,
      );
      final feedback = FeedbackModel(
        sentence: state.userSentence,
        aiResponse: result.aiResponse,
        createdAt: DateTime.now(),
        microInsight: result.microInsight,
      );
      await repository.saveFeedback(feedback);
      state = state.copyWith(
        feedbackStatus: AppRequestStatus.success,
        feedback: feedback,
        clearErrorMessage: true,
      );
    } catch (_) {
      state = state.copyWith(
        feedbackStatus: AppRequestStatus.error,
        errorMessage: 'Could not generate feedback right now. Please retry.',
      );
    }
  }

  Future<void> resetChallenge() async {
    await repository.clearAll();
    final user = UserModel(
      name: 'User',
      mode: LearningMode.general,
      learningLevel: LearningLevel.beginner,
      weaknessInput: '',
      streak: 0,
      bestStreak: state.user.bestStreak,
      startDate: DateTime.now(),
    );
    final taskProgress = TaskProgressModel.empty(DateTime.now());
    await repository.saveUser(user);
    await repository.saveTaskProgress(taskProgress);
    await notificationSchedulerService.cancelAll();
    state = AppState(
      selectedMode: user.mode,
      weaknessInput: '',
      currentPlan: null,
      currentDayIndex: 0,
      streak: 0,
      taskProgress: taskProgress,
      completedDates: const {},
      planStatus: AppRequestStatus.idle,
      feedbackStatus: AppRequestStatus.idle,
      userSentence: '',
      user: user,
      feedback: null,
      errorMessage: null,
    );
  }

  TaskProgressModel _ensureDailyPracticeContent(
    TaskProgressModel progress, {
    required PlanModel? plan,
    required UserModel user,
  }) {
    final currentIndex = _calculateCurrentDayIndex(
      startDate: user.startDate,
      duration: plan?.duration ?? 7,
    );
    final currentDay = plan?.dayAt(currentIndex) ?? plan?.dayAt(0);
    final word = currentDay?.word.trim() ?? '';
    final weakness = user.weaknessInput;

    final physicalTasks = progress.physicalTasks.isNotEmpty || word.isEmpty
        ? progress.physicalTasks
        : physicalTaskService.generatePhysicalTasks(
            word: word,
            weakness: weakness,
            userLevel: currentIndex + 1,
          );

    final notifications = progress.notifications.isNotEmpty || word.isEmpty
        ? progress.notifications
        : practiceNotificationService.generateNotifications(
            word: word,
            weakness: weakness,
            userLevel: currentIndex + 1,
            streak: user.streak,
            physicalTasks: physicalTasks,
            coachingTip: state.feedback?.microInsight,
          );

    if (identical(physicalTasks, progress.physicalTasks) &&
        identical(notifications, progress.notifications)) {
      return progress;
    }

    return progress.copyWith(
      word: word,
      physicalTasks: physicalTasks,
      notifications: notifications,
    );
  }

  Future<void> setDailyNotifications(bool value) async {
    final updatedUser = state.user.copyWith(dailyNotifications: value);
    final updatedProgress = value
        ? state.taskProgress.copyWith(
            notifications: practiceNotificationService.generateNotifications(
              word: state.taskProgress.word.isNotEmpty
                  ? state.taskProgress.word
                  : state.currentDay?.word ?? '',
              weakness: state.weaknessInput,
              userLevel: state.currentDayIndex + 1,
              streak: state.streak,
              physicalTasks: state.taskProgress.physicalTasks,
              coachingTip: state.feedback?.microInsight,
            ),
          )
        : state.taskProgress.copyWith(notifications: const []);
    state = state.copyWith(user: updatedUser, taskProgress: updatedProgress);
    await repository.saveUser(updatedUser);
    await repository.saveTaskProgress(updatedProgress);
    if (value) {
      await notificationSchedulerService.rescheduleForState(
        user: updatedUser,
        plan: state.currentPlan,
        progress: updatedProgress,
      );
    } else {
      await notificationSchedulerService.cancelAll();
    }
  }

  Future<void> setUserName(String value) async {
    final trimmed = value.trim().isEmpty ? 'User' : value.trim();
    if (state.user.name == trimmed) {
      return;
    }

    final updatedUser = state.user.copyWith(name: trimmed);
    state = state.copyWith(user: updatedUser);
    await repository.saveUser(updatedUser);
    await notificationSchedulerService.rescheduleForState(
      user: updatedUser,
      plan: state.currentPlan,
      progress: state.taskProgress,
    );
  }

  Future<void> setReminderTime(String value) async {
    if (state.user.reminderTime == value) {
      return;
    }

    final updatedUser = state.user.copyWith(reminderTime: value);
    state = state.copyWith(user: updatedUser);
    await repository.saveUser(updatedUser);
    await notificationSchedulerService.rescheduleForState(
      user: updatedUser,
      plan: state.currentPlan,
      progress: state.taskProgress,
    );
  }

  @override
  void dispose() {
    _weaknessWriteTimer?.cancel();
    super.dispose();
  }
}

final taskProgressProvider = StateNotifierProvider<AppController, AppState>((
  ref,
) {
  return AppController(
    repository: ref.read(appRepositoryProvider),
    aiService: ref.read(aiServiceProvider),
    physicalTaskService: ref.read(physicalTaskServiceProvider),
    practiceNotificationService: ref.read(practiceNotificationServiceProvider),
    notificationSchedulerService: ref.read(
      notificationSchedulerServiceProvider,
    ),
  );
});
