// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:true_voice/models/learning_level.dart';
import 'package:true_voice/models/learning_mode.dart';
import 'package:true_voice/state/task_progress_provider.dart';
import 'package:true_voice/theme/app_theme.dart';
import 'package:true_voice/widgets/card_container.dart';
import 'package:true_voice/widgets/custom_button.dart';
import 'package:true_voice/widgets/screen_shell.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  static const route = '/';

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final TextEditingController weaknessController = TextEditingController();

  @override
  void initState() {
    super.initState();
    weaknessController.text = ref.read(taskProgressProvider).weaknessInput;
    weaknessController.addListener(() {
      ref
          .read(taskProgressProvider.notifier)
          .setWeaknessInput(weaknessController.text);
    });
  }

  @override
  void dispose() {
    weaknessController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(taskProgressProvider);
    final textTheme = Theme.of(context).textTheme;
    final isGeneral = state.selectedMode == LearningMode.general;
    final selectedLevel = state.user.learningLevel;

    return ScreenShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.accentCoral, width: 1.6),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentCoral.withValues(alpha: 0.2),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(6),
              child: ClipOval(
                child: Image.asset('logo.png', fit: BoxFit.cover),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'ARTICULATE',
            style: textTheme.labelMedium?.copyWith(
              color: AppColors.accentCoral,
            ),
          ),
          const SizedBox(height: 8),
          Text('Your personal\nspeech coach.', style: textTheme.headlineLarge),
          const SizedBox(height: 8),
          Text(
            'Tell us how you\'d like to grow. We\'ll build a plan around you.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          Text('CHOOSE YOUR PATH', style: textTheme.labelMedium),
          const SizedBox(height: 8),
          _ModeChoice(
            title: 'General Learning',
            subtitle: 'Grammar, vocabulary and pronunciation basics',
            selected: isGeneral,
            onTap: () => ref
                .read(taskProgressProvider.notifier)
                .setSelectedMode(LearningMode.general),
          ),
          _ModeChoice(
            title: 'Target a Weakness',
            subtitle: 'Focus on the one thing that holds you back',
            selected: !isGeneral,
            onTap: () => ref
                .read(taskProgressProvider.notifier)
                .setSelectedMode(LearningMode.specific),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: isGeneral
                ? Column(
                    key: const ValueKey('general'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 2),
                      Text('PICK YOUR LEVEL', style: textTheme.labelMedium),
                      const SizedBox(height: 8),
                      Row(
                        children: LearningLevel.values
                            .map(
                              (level) => Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: level == LearningLevel.expert
                                        ? 0
                                        : 8,
                                  ),
                                  child: _LevelChoice(
                                    title: level.label,
                                    selected: selectedLevel == level,
                                    onTap: () => ref
                                        .read(taskProgressProvider.notifier)
                                        .setLearningLevel(level),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Word difficulty in General Learning follows this level.',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  )
                : Column(
                    key: const ValueKey('specific'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 2),
                      TextField(
                        controller: weaknessController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText:
                              'e.g. I mix F and V sounds, or I struggle with past tense.',
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'More detail means a better plan. Be honest.',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          CustomButton(
            label: 'Build My Plan',
            onPressed: () async {
              await ref
                  .read(taskProgressProvider.notifier)
                  .setWeaknessInput(weaknessController.text);
              if (!mounted) return;

              // Show loading dialog
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (dialogContext) => Dialog(
                  backgroundColor: const Color(0xFF0F0A14),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation(
                              AppColors.accentCoral,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Building Your Plan',
                          style: Theme.of(dialogContext).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Crafting a personalized learning experience...',
                          style: Theme.of(dialogContext).textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );

              // Generate plan
              await ref.read(taskProgressProvider.notifier).generatePlan();

              if (!mounted) return;
              Navigator.pop(context); // Close loading dialog
              Navigator.pushReplacementNamed(context, '/home');
            },
            icon: Icons.arrow_forward_rounded,
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              'No account needed to start',
              style: textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeChoice extends StatelessWidget {
  const _ModeChoice({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CardContainer(
      onTap: onTap,
      borderColor: selected ? AppColors.accentCoral : AppColors.borderDefault,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 3),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? AppColors.accentCoral
                    : const Color(0xFF2A2A3E),
                width: 2,
              ),
              color: selected ? AppColors.accentCoral : Colors.transparent,
            ),
            child: selected
                ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                : null,
          ),
        ],
      ),
    );
  }
}

class _LevelChoice extends StatelessWidget {
  const _LevelChoice({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CardContainer(
      onTap: onTap,
      borderColor: selected ? AppColors.accentCoral : AppColors.borderDefault,
      child: Center(
        child: Text(
          title,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: selected ? AppColors.accentCoral : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
