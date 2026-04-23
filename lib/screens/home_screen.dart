import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:true_voice/models/daily_plan.dart';
import 'package:true_voice/models/learning_mode.dart';
import 'package:true_voice/models/practice_notification_model.dart';
import 'package:true_voice/models/task_progress_model.dart';
import 'package:true_voice/services/celebration_service.dart';
import 'package:true_voice/state/task_progress_provider.dart';
import 'package:true_voice/theme/app_theme.dart';
import 'package:true_voice/widgets/card_container.dart';
import 'package:true_voice/widgets/custom_button.dart';
import 'package:true_voice/widgets/flow_nav_bar.dart';
import 'package:true_voice/widgets/pronounce_button.dart';
import 'package:true_voice/widgets/shimmer_placeholder.dart';
import 'package:true_voice/widgets/socials.dart';
import 'package:true_voice/widgets/task_item.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  static const route = '/home';

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _missionCelebrateController;
  late final AnimationController _streakPulseController;
  late final ProviderSubscription<AppState> _stateSubscription;

  double _lastMissionProgress = 0;
  int _lastStreak = 0;
  int _lastDayIndexForPopup = -1;

  @override
  void initState() {
    super.initState();
    _missionCelebrateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _streakPulseController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 420),
          reverseDuration: const Duration(milliseconds: 320),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _streakPulseController.reverse();
          }
        });

    final initial = ref.read(taskProgressProvider);
    _lastMissionProgress = _progressFor(initial);
    _lastStreak = initial.streak;
    _lastDayIndexForPopup = initial.currentDayIndex;

    _stateSubscription = ref.listenManual<AppState>(taskProgressProvider, (
      previous,
      next,
    ) {
      final missionProgress = _progressFor(next);
      if (_lastMissionProgress < 1.0 && missionProgress >= 1.0) {
        _triggerMissionCelebration();
      }

      if (next.streak > _lastStreak) {
        _triggerStreakCelebration(next.streak);
      }

      // Show 5-day milestone popup
      if (next.currentDayIndex >= 4 && _lastDayIndexForPopup < 4 && mounted) {
        _showFiveDayMilestonePopup();
        _lastDayIndexForPopup = next.currentDayIndex;
      }

      _lastMissionProgress = missionProgress;
      _lastStreak = next.streak;
    });
  }

  @override
  void dispose() {
    _stateSubscription.close();
    _missionCelebrateController.dispose();
    _streakPulseController.dispose();
    super.dispose();
  }

  double _progressFor(AppState state) {
    if (state.physicalTasksTotal == 0) {
      return 0;
    }
    return state.physicalTasksDone / state.physicalTasksTotal;
  }

  void _triggerMissionCelebration() {
    _missionCelebrateController.forward(from: 0);
    unawaited(
      CelebrationService.instance.playCue(
        phrase: 'Hooray! Daily missions complete!',
      ),
    );
  }

  void _triggerStreakCelebration(int streak) {
    _streakPulseController.forward(from: 0);
    unawaited(
      CelebrationService.instance.playCue(
        phrase: 'Great work! You reached $streak day streak!',
      ),
    );
  }

  void _showFiveDayMilestonePopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0F0A14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          '🎉 5 Days Strong!',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: AppColors.accentCoral),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You\'ve completed 5 days of learning! You\'re improving every day.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Follow us on social media for more tips and support your journey!',
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: AppColors.accentCoral),
            ),
            const SizedBox(height: 12),
            const SocialButtons(isOneColor: true, color: AppColors.accentCoral),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Keep Learning',
              style: TextStyle(color: AppColors.accentCoral),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(taskProgressProvider);
    final textTheme = Theme.of(context).textTheme;
    final displayName = state.user.name.trim().isEmpty
        ? 'User'
        : state.user.name.trim();
    final isGeneralMode = state.selectedMode == LearningMode.general;
    final missionsDone = state.physicalTasksDone;
    final missionsTotal = state.physicalTasksTotal;
    final missionProgress = _progressFor(state);
    final loadingWord = state.isPlanLoading || state.currentDay == null;
    final currentDay =
        state.currentDay ??
        const DailyPlan(
          day: 1,
          word: 'Vivid',
          meaning: 'Intensely bright or clear.',
          example: 'She painted a vivid picture of city life.',
          pronunciationTip: 'Upper teeth rest on the lower lip for V.',
          tasks: ['Speak', 'Write', 'Aware'],
          phonetics: ['V', 'ɪ', 'v', 'ɪd'],
        );
    final wordTag = loadingWord
        ? 'word-loading-title'
        : 'word-${currentDay.word.toLowerCase()}-title';

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Good morning', style: textTheme.bodySmall),
                          Text(displayName, style: textTheme.titleLarge),
                        ],
                      ),
                      TweenAnimationBuilder<double>(
                        key: ValueKey(state.streak),
                        tween: Tween(begin: 0.94, end: 1.0),
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.elasticOut,
                        builder: (context, scale, child) {
                          return Transform.scale(scale: scale, child: child);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.accentCoral.withValues(
                                alpha: 0.7,
                              ),
                            ),
                            color: AppColors.bgSurface,
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x22FF5533),
                                blurRadius: 16,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.local_fire_department_rounded,
                                color: AppColors.accentCoral,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${state.streak}',
                                style: textTheme.labelLarge,
                              ),
                              const SizedBox(width: 4),
                              Text('day streak', style: textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CardContainer(
                    backgroundColor: const Color(0xFF0A0A12),
                    borderColor: const Color(0xFF1F1015),
                    leadingAccent: AppColors.accentCoral,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TODAY\'S FOCUS',
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.accentCoral,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          state.currentPlan?.focusArea ?? 'Learning focus',
                          style: textTheme.titleLarge,
                        ),
                        Text(
                          'Day ${state.currentDayIndex + 1} of ${state.currentPlan?.duration ?? 7}',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  CardContainer(
                    onTap: loadingWord
                        ? null
                        : () => Navigator.pushNamed(context, '/word-detail'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'WORD OF THE DAY',
                                  style: textTheme.labelMedium,
                                ),
                                loadingWord
                                    ? const ShimmerPlaceholder(
                                        width: 140,
                                        height: 38,
                                      )
                                    : Hero(
                                        tag: wordTag,
                                        child: Material(
                                          color: Colors.transparent,
                                          child: Text(
                                            currentDay.word,
                                            style: textTheme.headlineLarge,
                                          ),
                                        ),
                                      ),
                                const SizedBox(height: 6),
                                PronounceButton(
                                  text: loadingWord
                                      ? 'Loading'
                                      : currentDay.word,
                                  label: 'Hear word',
                                ),
                                Text(
                                  loadingWord
                                      ? 'Preparing today\'s word...'
                                      : '/${currentDay.word.toLowerCase()}/ - adjective',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.accentCoral,
                              size: 30,
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(height: 1),
                        ),
                        if (loadingWord)
                          const Column(
                            children: [
                              ShimmerPlaceholder(height: 18),
                              SizedBox(height: 8),
                              ShimmerPlaceholder(height: 18),
                            ],
                          )
                        else ...[
                          Text(
                            '"${currentDay.example}"',
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          PronounceButton(
                            text: currentDay.example,
                            label: 'Hear sentence',
                          ),
                        ],
                      ],
                    ),
                  ),
                  Text('TODAY\'S TASKS', style: textTheme.labelMedium),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      TaskItem(
                        label: isGeneralMode ? 'Pronounce' : 'Speak',
                        icon: Icons.mic_none_rounded,
                        active: state.taskProgress.tasksCompleted[0],
                      ),
                      const SizedBox(width: 7),
                      TaskItem(
                        label: isGeneralMode ? 'Meaning' : 'Write',
                        icon: Icons.edit_note_rounded,
                        active: state.taskProgress.tasksCompleted[1],
                      ),
                      const SizedBox(width: 7),
                      TaskItem(
                        label: isGeneralMode ? 'Use' : 'Aware',
                        icon: Icons.visibility_outlined,
                        active: state.taskProgress.tasksCompleted[2],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text('REAL PRACTICE', style: textTheme.labelMedium),
                  const SizedBox(height: 8),
                  Stack(
                    children: [
                      CardContainer(
                        backgroundColor: const Color(0xFF0A0A12),
                        borderColor: const Color(0xFF1F1015),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Today\'s Completion',
                                        style: textTheme.labelMedium,
                                      ),
                                      const SizedBox(height: 6),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: LinearProgressIndicator(
                                          minHeight: 7,
                                          value: missionProgress,
                                          backgroundColor:
                                              AppColors.borderDefault,
                                          valueColor:
                                              const AlwaysStoppedAnimation<
                                                Color
                                              >(AppColors.accentCoral),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '$missionsDone of $missionsTotal missions done',
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.accentCoral,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${(missionProgress * 100).round()}%',
                                    style: textTheme.labelMedium?.copyWith(
                                      color: AppColors.accentCoral,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (state
                                .taskProgress
                                .notifications
                                .isNotEmpty) ...[
                              Text(
                                'Today\'s reminders',
                                style: textTheme.labelMedium,
                              ),
                              const SizedBox(height: 8),
                              ...state.taskProgress.notifications.map(
                                (item) => _ReminderTile(item: item),
                              ),
                              const SizedBox(height: 10),
                            ],
                            if (state.taskProgress.physicalTasks.isEmpty)
                              Text(
                                'Your daily practice tasks will appear once your plan is generated.',
                                style: textTheme.bodySmall,
                              )
                            else
                              ...state.taskProgress.physicalTasks
                                  .asMap()
                                  .entries
                                  .map(
                                    (entry) => _StaggerReveal(
                                      index: entry.key,
                                      child: _MissionTile(
                                        task: entry.value,
                                        onToggle: () => ref
                                            .read(taskProgressProvider.notifier)
                                            .togglePhysicalTask(entry.value.id),
                                      ),
                                    ),
                                  ),
                          ],
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: _MissionCelebrationOverlay(
                            controller: _missionCelebrateController,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  CustomButton(
                    label: state.todayComplete
                        ? 'Review Today\'s Feedback'
                        : 'Start Today\'s Challenge',
                    onPressed: () => Navigator.pushNamed(
                      context,
                      state.hasPlan ? '/tasks' : '/',
                    ),
                    icon: Icons.arrow_forward_rounded,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: FlowNavBar(
        index: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.pushNamed(context, '/progress');
          }
          if (index == 2) {
            Navigator.pushNamed(context, '/profile');
          }
        },
      ),
    );
  }
}

class _MissionTile extends StatelessWidget {
  const _MissionTile({required this.task, required this.onToggle});

  final PhysicalTaskItem task;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final categoryColor = switch (task.category) {
      PhysicalTaskCategory.speak => const Color(0xFF2FA7FF),
      PhysicalTaskCategory.grammar => const Color(0xFFF6C454),
      PhysicalTaskCategory.realLife => const Color(0xFF35D39A),
    };

    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: task.done ? const Color(0xFF121C12) : AppColors.bgSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: task.done ? AppColors.accentLime : AppColors.borderDefault,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              task.done
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: task.done ? AppColors.accentLime : AppColors.textMuted,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: categoryColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: categoryColor.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      task.category.label,
                      style: textTheme.bodySmall?.copyWith(
                        color: categoryColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    task.title,
                    style: textTheme.bodyMedium?.copyWith(
                      decoration: task.done ? TextDecoration.lineThrough : null,
                      color: task.done
                          ? AppColors.textMuted
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({required this.item});

  final PracticeNotificationItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = switch (item.type) {
      PracticeNotificationType.weaknessReminder => const Color(0xFFFF8A65),
      PracticeNotificationType.wordUsageReminder => const Color(0xFF61D6FF),
      PracticeNotificationType.realLifeTaskReminder => const Color(0xFF35D39A),
      PracticeNotificationType.progressEncouragement => AppColors.accentLime,
      PracticeNotificationType.microPracticeReminder => AppColors.accentSoft,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.type.label.toUpperCase(),
            style: textTheme.labelMedium?.copyWith(color: color),
          ),
          const SizedBox(height: 4),
          Text(item.title, style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(item.body, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _StaggerReveal extends StatefulWidget {
  const _StaggerReveal({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_StaggerReveal> createState() => _StaggerRevealState();
}

class _StaggerRevealState extends State<_StaggerReveal> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(Duration(milliseconds: 75 * widget.index), () {
      if (!mounted) {
        return;
      }
      setState(() {
        _visible = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: _visible ? Offset.zero : const Offset(0, 0.08),
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: _visible ? 1 : 0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

class _MissionCelebrationOverlay extends StatelessWidget {
  const _MissionCelebrationOverlay({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final t = controller.value;
        if (t <= 0) {
          return const SizedBox.shrink();
        }

        final fade = (1 - t).clamp(0.0, 1.0);
        final scale = 0.88 + (0.24 * Curves.easeOutBack.transform(t));
        return Opacity(
          opacity: fade,
          child: Stack(
            children: [
              Positioned(
                right: 22,
                top: 14 - (20 * t),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 16,
                  color: AppColors.accentCoral.withValues(alpha: 0.9),
                ),
              ),
              Positioned(
                right: 62,
                top: 26 - (16 * t),
                child: Icon(
                  Icons.star_rounded,
                  size: 13,
                  color: AppColors.accentLime.withValues(alpha: 0.9),
                ),
              ),
              Positioned.fill(
                child: Center(
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF132316).withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.accentLime),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.accentLime,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Missions Complete',
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(color: AppColors.accentLime),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
