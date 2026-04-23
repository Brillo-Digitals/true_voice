import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:true_voice/models/learning_mode.dart';
import 'package:true_voice/screens/word_detail_screen.dart';
import 'package:true_voice/state/task_progress_provider.dart';
import 'package:true_voice/theme/app_theme.dart';
import 'package:true_voice/widgets/card_container.dart';
import 'package:true_voice/widgets/custom_button.dart';
import 'package:true_voice/widgets/flow_nav_bar.dart';
import 'package:true_voice/widgets/socials.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  static const route = '/profile';

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: ref.read(taskProgressProvider).user.name,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _changeReminderTime(String currentValue) async {
    final initial = _parseTimeOfDay(currentValue);
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) {
      return;
    }

    final formatted = picked.format(context);
    await ref.read(taskProgressProvider.notifier).setReminderTime(formatted);
  }

  TimeOfDay _parseTimeOfDay(String value) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})\s*([AP]M)$').firstMatch(value);
    if (match == null) {
      return const TimeOfDay(hour: 8, minute: 0);
    }

    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final suffix = match.group(3)!.toUpperCase();
    if (suffix == 'PM' && hour != 12) {
      hour += 12;
    }
    if (suffix == 'AM' && hour == 12) {
      hour = 0;
    }
    return TimeOfDay(hour: hour, minute: minute);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(taskProgressProvider);
    final textTheme = Theme.of(context).textTheme;
    final currentGoal = state.currentPlan?.focusArea ?? 'Improve pronunciation';
    final learningMode = state.selectedMode.label;
    final user = state.user;
    final displayName = user.name.trim().isEmpty ? 'User' : user.name.trim();
    final avatarLetter = displayName.substring(0, 1).toUpperCase();
    final learnedWordMap = <String, DateTime>{};
    for (final progress
        in ref
            .read(appRepositoryProvider)
            .loadAllProgress()
            .where((progress) => progress.word.trim().isNotEmpty)) {
      final key = progress.word.trim().toLowerCase();
      final existing = learnedWordMap[key];
      if (existing == null || progress.date.isAfter(existing)) {
        learnedWordMap[key] = progress.date;
      }
    }
    final learnedWords = learnedWordMap.entries.toList()
      ..sort((left, right) => right.value.compareTo(left.value));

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
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: AppColors.accentCoral,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(avatarLetter, style: textTheme.titleMedium),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(displayName, style: textTheme.titleLarge),
                          Text(
                            'Member since ${_formatDate(user.startDate)}',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('PROFILE', style: textTheme.labelMedium),
                  const SizedBox(height: 6),
                  CardContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _nameController,
                                decoration: const InputDecoration(
                                  hintText: 'User name',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 88,
                              child: CustomButton(
                                label: 'Save',
                                onPressed: () => ref
                                    .read(taskProgressProvider.notifier)
                                    .setUserName(_nameController.text),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Your profile name defaults to User until you change it.',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('CURRENT GOAL', style: textTheme.labelMedium),
                  const SizedBox(height: 6),
                  CardContainer(
                    leadingAccent: AppColors.accentCoral,
                    backgroundColor: const Color(0xFF0F0A09),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(currentGoal, style: textTheme.titleMedium),
                        const SizedBox(height: 3),
                        Text(
                          '${state.user.mode == LearningMode.specific ? 'Targeted' : 'General'} training - Day ${state.currentDayIndex + 1} of ${state.currentPlan?.duration ?? 7}',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  Text('SETTINGS', style: textTheme.labelMedium),
                  const SizedBox(height: 6),
                  CardContainer(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 0,
                    ),
                    child: Column(
                      children: [
                        _SettingRow(
                          title: 'Focus Area',
                          value: currentGoal,
                          onTap: () {},
                        ),
                        _SettingRow(
                          title: 'Daily Reminder',
                          value: state.user.reminderTime,
                          onTap: () =>
                              _changeReminderTime(state.user.reminderTime),
                        ),
                        _SettingRow(
                          title: 'Learning Mode',
                          value: learningMode,
                          onTap: () {},
                        ),
                        _SwitchRow(
                          title: 'Daily Notifications',
                          value: state.user.dailyNotifications,
                          onChanged: (value) => ref
                              .read(taskProgressProvider.notifier)
                              .setDailyNotifications(value),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('GRAMMAR LEARNED', style: textTheme.labelMedium),
                  const SizedBox(height: 6),
                  CardContainer(
                    child: learnedWords.isEmpty
                        ? Text(
                            'Your learned words and grammar practice will appear here with dates.',
                            style: textTheme.bodyMedium,
                          )
                        : Column(
                            children: learnedWords
                                .map(
                                  (entry) => _LearnedWordRow(
                                    word: entry.key,
                                    dateLabel: _formatDate(entry.value),
                                    onTap: () => Navigator.pushNamed(
                                      context,
                                      WordDetailScreen.route,
                                      arguments: entry.key,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                  ),
                  const SizedBox(height: 14),
                  CustomButton(
                    label: 'Change Challenge Focus',
                    variant: ButtonVariant.outlined,
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/',
                      (route) => false,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CustomButton(
                    label: 'Reset Challenge',
                    variant: ButtonVariant.danger,
                    onPressed: () async {
                      await ref
                          .read(taskProgressProvider.notifier)
                          .resetChallenge();
                      if (context.mounted) {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/',
                          (route) => false,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Developed by Brillo Digitals',
                      style: textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Follow or contact us',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.accentCoral,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const SocialButtons(
                    isOneColor: true,
                    color: AppColors.accentCoral,
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Powered by AI',
                      style: textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: FlowNavBar(
        index: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushNamed(context, '/home');
          }
          if (index == 1) {
            Navigator.pushNamed(context, '/progress');
          }
        },
      ),
    );
  }
}

String _formatDate(DateTime date) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

class _LearnedWordRow extends StatelessWidget {
  const _LearnedWordRow({
    required this.word,
    required this.dateLabel,
    required this.onTap,
  });

  final String word;
  final String dateLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFF181826))),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(word, style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(dateLabel, style: textTheme.bodySmall),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.accentCoral,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.title,
    required this.value,
    required this.onTap,
  });

  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFF181826))),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            Text(
              '$value  >',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.accentCoral),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.accentCoral,
            inactiveThumbColor: AppColors.textMuted,
            inactiveTrackColor: AppColors.borderDefault,
          ),
        ],
      ),
    );
  }
}
