import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:true_voice/state/task_progress_provider.dart';
import 'package:true_voice/theme/app_theme.dart';
import 'package:true_voice/widgets/card_container.dart';
import 'package:true_voice/widgets/flow_nav_bar.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  static const route = '/progress';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(taskProgressProvider);
    final textTheme = Theme.of(context).textTheme;
    final completedDates = state.completedDates;
    final todayKey = _dateKey(DateTime.now());
    final hasPracticeToday = state.taskProgress.tasksCompleted.any(
      (done) => done,
    );
    final inProgressToday =
        hasPracticeToday && !completedDates.contains(todayKey);
    final wordsLearned = completedDates.length + (inProgressToday ? 1 : 0);
    final tasksDone =
        (completedDates.length * 3) +
        (inProgressToday
            ? state.taskProgress.tasksCompleted.where((done) => done).length
            : 0);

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
                      Text('Your Progress', style: textTheme.titleLarge),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.borderDefault),
                          color: AppColors.bgSurface,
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
                              '${state.streak} days',
                              style: textTheme.labelLarge,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CardContainer(
                    padding: const EdgeInsets.symmetric(
                      vertical: 20,
                      horizontal: 14,
                    ),
                    child: Column(
                      children: [
                        Text('CURRENT STREAK', style: textTheme.labelMedium),
                        const SizedBox(height: 8),
                        Text(
                          '${state.streak}',
                          style: textTheme.headlineLarge?.copyWith(
                            fontSize: 64,
                            fontWeight: FontWeight.w800,
                            color: AppColors.accentCoral,
                          ),
                        ),
                        Text(
                          'days in a row - personal best: ${state.user.bestStreak}',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  Text('APRIL 2026', style: textTheme.labelMedium),
                  const SizedBox(height: 6),
                  CardContainer(
                    padding: const EdgeInsets.all(10),
                    child: _CalendarGrid(completedDates: completedDates),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: CardContainer(
                          margin: const EdgeInsets.only(bottom: 10, right: 4),
                          child: Column(
                            children: [
                              Text(
                                'WORDS LEARNED',
                                style: textTheme.labelMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$wordsLearned',
                                style: textTheme.headlineMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: CardContainer(
                          margin: const EdgeInsets.only(bottom: 10, left: 4),
                          child: Column(
                            children: [
                              Text('TASKS DONE', style: textTheme.labelMedium),
                              const SizedBox(height: 4),
                              Text(
                                '$tasksDone',
                                style: textTheme.headlineMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  CardContainer(
                    leadingAccent: AppColors.accentCoral,
                    backgroundColor: const Color(0xFF0F0A09),
                    child: Text(
                      'Consistency beats intensity. You are not just learning words, you are rewiring how you speak.',
                      style: textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: FlowNavBar(
        index: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushNamed(context, '/home');
          }
          if (index == 2) {
            Navigator.pushNamed(context, '/profile');
          }
        },
      ),
    );
  }

  String _dateKey(DateTime date) {
    final local = date.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({required this.completedDates});

  final List<String> days = const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  final Set<String> completedDates;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();
    final today = now.day;
    final currentMonth = now.month;
    final currentYear = now.year;

    String keyForDay(int day) {
      final month = currentMonth.toString().padLeft(2, '0');
      final paddedDay = day.toString().padLeft(2, '0');
      return '$currentYear-$month-$paddedDay';
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 35,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemBuilder: (context, index) {
        if (index < 7) {
          return Center(child: Text(days[index], style: textTheme.bodySmall));
        }

        final dayNumber = index - 4;
        if (dayNumber < 1 || dayNumber > 30) {
          return const SizedBox.shrink();
        }

        final isDone = completedDates.contains(keyForDay(dayNumber));
        final isToday = dayNumber == today;

        return Container(
          decoration: BoxDecoration(
            color: isDone ? AppColors.accentCoral : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            border: isToday ? Border.all(color: AppColors.accentCoral) : null,
          ),
          alignment: Alignment.center,
          child: Text(
            '$dayNumber',
            style: textTheme.bodySmall?.copyWith(
              color: isDone
                  ? Colors.white
                  : (isToday ? AppColors.accentCoral : const Color(0xFF3A3A55)),
            ),
          ),
        );
      },
    );
  }
}
