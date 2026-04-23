import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:true_voice/models/daily_plan.dart';
import 'package:true_voice/models/learning_mode.dart';
import 'package:true_voice/models/task_progress_model.dart';
import 'package:true_voice/state/task_progress_provider.dart';
import 'package:true_voice/theme/app_theme.dart';
import 'package:true_voice/widgets/card_container.dart';
import 'package:true_voice/widgets/custom_button.dart';
import 'package:true_voice/widgets/pronounce_button.dart';
import 'package:true_voice/widgets/progress_indicator.dart' as app_widgets;
import 'package:true_voice/widgets/screen_shell.dart';
import 'package:true_voice/widgets/shimmer_placeholder.dart';

class TaskScreen extends ConsumerStatefulWidget {
  const TaskScreen({super.key});

  static const route = '/tasks';

  @override
  ConsumerState<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends ConsumerState<TaskScreen> {
  final TextEditingController sentenceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    sentenceController.text = ref
        .read(taskProgressProvider)
        .taskProgress
        .userSentence;
    sentenceController.addListener(() {
      ref
          .read(taskProgressProvider.notifier)
          .setUserSentence(sentenceController.text);
    });
  }

  @override
  void dispose() {
    sentenceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(taskProgressProvider);
    final progress = state.taskProgress;
    final step = progress.currentStep;
    final currentDay =
        state.currentDay ??
        const DailyPlan(
          day: 1,
          word: 'Vivid',
          meaning: 'Intensely bright or clear.',
          example: 'She painted a vivid picture of city life.',
          pronunciationTip: 'Upper teeth rest on the lower lip for V.',
          tasks: ['Speak', 'Write', 'Aware'],
          phonetics: ['V', 'Éª', 'v', 'Éªd'],
        );
    final textTheme = Theme.of(context).textTheme;
    final focusArea = state.currentPlan?.focusArea ?? state.weaknessInput;
    final soundFocus = _SoundFocus.from(focusArea: focusArea, day: currentDay);
    final isGeneralMode = state.selectedMode == LearningMode.general;

    return ScreenShell(
      title: 'TODAY\'S CHALLENGE',
      showBack: true,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 5),
          app_widgets.ProgressIndicator(currentStep: step, totalSteps: 3),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: switch (step) {
              1 => _SpeakTask(
                key: const ValueKey(1),
                day: currentDay,
                soundFocus: soundFocus,
                isGeneralMode: isGeneralMode,
                onDone: () => ref
                    .read(taskProgressProvider.notifier)
                    .markTaskOneComplete(),
              ),
              2 => _WriteTask(
                key: const ValueKey(2),
                day: currentDay,
                controller: sentenceController,
                soundFocus: soundFocus,
                isGeneralMode: isGeneralMode,
                onDone: () async {
                  await ref
                      .read(taskProgressProvider.notifier)
                      .submitSentence(sentenceController.text);
                },
              ),
              _ => _AwarenessTask(
                key: const ValueKey(3),
                day: currentDay,
                soundFocus: soundFocus,
                isGeneralMode: isGeneralMode,
                onAnswer: (level) async {
                  await ref
                      .read(taskProgressProvider.notifier)
                      .submitAwareness(level);
                  if (mounted) {
                    // ignore: use_build_context_synchronously
                    Navigator.pushNamed(context, '/feedback');
                  }
                },
              ),
            },
          ),
          const SizedBox(height: 10),
          CustomButton(
            label: 'Prev',
            variant: ButtonVariant.outlined,
            icon: Icons.arrow_back_rounded,
            onPressed: () {
              if (step > 1) {
                ref.read(taskProgressProvider.notifier).goToTaskStep(step - 1);
                return;
              }
              Navigator.maybePop(context);
            },
          ),
          const SizedBox(height: 8),
          Text('Task $step of 3', style: textTheme.bodySmall),
          const SizedBox(height: 14),
          if (state.feedbackStatus == AppRequestStatus.loading)
            const CardContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerPlaceholder(width: 160, height: 18),
                  SizedBox(height: 10),
                  ShimmerPlaceholder(height: 18),
                  SizedBox(height: 8),
                  ShimmerPlaceholder(height: 18),
                ],
              ),
            ),
          const SizedBox(height: 14),
          if (state.taskProgress.physicalTasks.isNotEmpty)
            CardContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('REAL PRACTICE', style: textTheme.labelMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Your app tasks are above. These real-world missions stay in sync with today\'s plan.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  ...state.taskProgress.physicalTasks
                      .take(2)
                      .map((task) => _PhysicalTaskPreview(task: task)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PhysicalTaskPreview extends StatelessWidget {
  const _PhysicalTaskPreview({required this.task});

  final PhysicalTaskItem task;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            task.done
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 18,
            color: task.done ? AppColors.accentLime : AppColors.textMuted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              task.title,
              style: textTheme.bodyMedium?.copyWith(
                color: task.done ? AppColors.textMuted : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeakTask extends StatelessWidget {
  const _SpeakTask({
    super.key,
    required this.day,
    required this.soundFocus,
    required this.isGeneralMode,
    required this.onDone,
  });

  final DailyPlan day;
  final _SoundFocus soundFocus;
  final bool isGeneralMode;
  final VoidCallback onDone;

  List<InlineSpan> _highlightExample(TextStyle? baseStyle) {
    final regex = RegExp(r"(\s+|[^\w']+)");
    final parts = day.example.split(regex);
    final separators = regex
        .allMatches(day.example)
        .map((m) => m.group(0) ?? '')
        .toList();
    final spans = <InlineSpan>[];

    for (var i = 0; i < parts.length; i++) {
      final part = parts[i];
      if (part.isNotEmpty) {
        final lower = part.toLowerCase();
        final hasTarget = lower.contains(soundFocus.targetSound.toLowerCase());
        final hasContrast = lower.contains(
          soundFocus.contrastSound.toLowerCase(),
        );
        spans.add(
          TextSpan(
            text: part,
            style: baseStyle?.copyWith(
              color: hasTarget
                  ? AppColors.accentCoral
                  : hasContrast
                  ? AppColors.textMuted
                  : AppColors.textPrimary,
            ),
          ),
        );
      }
      if (i < separators.length) {
        spans.add(TextSpan(text: separators[i], style: baseStyle));
      }
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isGeneralMode ? 'TASK 1 OF 3 - PRONOUNCE' : 'TASK 1 OF 3 - SPEAK',
          style: textTheme.labelMedium?.copyWith(color: AppColors.accentCoral),
        ),
        const SizedBox(height: 6),
        Text(
          isGeneralMode
              ? 'Pronounce ${day.word} clearly'
              : 'Say ${day.word} out loud',
          style: textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(day.pronunciationTip, style: textTheme.bodyMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            PronounceButton(text: day.word, label: 'Hear word'),
            const SizedBox(width: 8),
            PronounceButton(text: day.example, label: 'Hear example'),
          ],
        ),
        const SizedBox(height: 10),
        CardContainer(
          backgroundColor: const Color(0xFF0A0A12),
          child: RichText(
            text: TextSpan(
              style: textTheme.titleMedium,
              children: [
                const TextSpan(text: '"'),
                ..._highlightExample(textTheme.titleMedium),
                const TextSpan(text: '"'),
              ],
            ),
          ),
        ),
        CardContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('TIP', style: textTheme.labelMedium),
              const SizedBox(height: 5),
              Text(
                'Orange words are ${soundFocus.targetSound.toUpperCase()} (target sound). Gray words are ${soundFocus.contrastSound.toUpperCase()} (confusable sound). Put your hand on your throat and compare both.',
                style: textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        if (isGeneralMode)
          CardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MEANING PREVIEW', style: textTheme.labelMedium),
                const SizedBox(height: 5),
                Text(day.meaning, style: textTheme.bodyMedium),
              ],
            ),
          ),
        Center(
          child: Text(
            'Offline practice - no recording',
            style: textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: 8),
        CustomButton(
          label: isGeneralMode
              ? 'Done - Move to Meaning'
              : 'Done - Move to Write',
          onPressed: onDone,
          icon: Icons.arrow_forward_rounded,
        ),
      ],
    );
  }
}

class _WriteTask extends StatelessWidget {
  const _WriteTask({
    super.key,
    required this.day,
    required this.controller,
    required this.soundFocus,
    required this.isGeneralMode,
    required this.onDone,
  });

  final DailyPlan day;
  final TextEditingController controller;
  final _SoundFocus soundFocus;
  final bool isGeneralMode;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isGeneralMode ? 'TASK 2 OF 3 - MEANING' : 'TASK 2 OF 3 - WRITE',
          style: textTheme.labelMedium?.copyWith(color: AppColors.accentCoral),
        ),
        const SizedBox(height: 6),
        Text(
          isGeneralMode
              ? 'Understand and use ${day.word}'
              : 'Write a sentence with ${day.word}',
          style: textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          isGeneralMode
              ? 'Read the meaning below, rewrite it in your own words, then use ${day.word.toLowerCase()} in one sentence.'
              : 'Use the word ${day.word.toLowerCase()} naturally in a sentence. Focus on correct spelling.',
          style: textTheme.bodyMedium,
        ),
        if (isGeneralMode) ...[
          const SizedBox(height: 8),
          CardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('WORD MEANING', style: textTheme.labelMedium),
                const SizedBox(height: 5),
                Text(day.meaning, style: textTheme.bodyMedium),
                const SizedBox(height: 8),
                Text('EXAMPLE', style: textTheme.labelMedium),
                const SizedBox(height: 5),
                Text('"${day.example}"', style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        PronounceButton(
          text: controller.text.trim().isEmpty ? day.example : controller.text,
          label: 'Hear sentence',
        ),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Write your response here...',
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isGeneralMode
              ? 'The AI coach will check pronunciation clues, meaning clarity, and natural usage.'
              : 'Your sentence will be reviewed by the AI coach.',
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        CustomButton(
          label: isGeneralMode
              ? 'Continue to Use Check'
              : 'Submit and Continue',
          onPressed: onDone,
          icon: Icons.arrow_forward_rounded,
        ),
      ],
    );
  }
}

class _AwarenessTask extends StatelessWidget {
  const _AwarenessTask({
    super.key,
    required this.day,
    required this.soundFocus,
    required this.isGeneralMode,
    required this.onAnswer,
  });

  final DailyPlan day;
  final _SoundFocus soundFocus;
  final bool isGeneralMode;
  final ValueChanged<AwarenessLevel> onAnswer;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isGeneralMode ? 'TASK 3 OF 3 - USE' : 'TASK 3 OF 3 - AWARENESS',
          style: textTheme.labelMedium?.copyWith(color: AppColors.accentCoral),
        ),
        const SizedBox(height: 6),
        Text(
          isGeneralMode ? 'Vocabulary use check' : 'Self-check',
          style: textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          isGeneralMode
              ? 'Reflect on pronunciation, meaning, and real-life usage of ${day.word}. No wrong answers.'
              : 'Think honestly about your ${day.word} practice. No wrong answers, this is your reflection.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 10),
        CardContainer(
          child: Text(
            isGeneralMode
                ? 'Can you explain "${day.word}" in your own words and use it naturally in a sentence today?'
                : 'Did you notice the ${soundFocus.targetSound.toUpperCase()} and ${soundFocus.contrastSound.toUpperCase()} difference while speaking today?',
            style: textTheme.titleMedium,
          ),
        ),
        CustomButton(
          label: 'Yes, I felt the difference',
          onPressed: () => onAnswer(AwarenessLevel.yes),
        ),
        const SizedBox(height: 8),
        CustomButton(
          label: 'Somewhat getting there',
          variant: ButtonVariant.outlined,
          onPressed: () => onAnswer(AwarenessLevel.somewhat),
        ),
        const SizedBox(height: 8),
        CustomButton(
          label: 'Not yet, still confused',
          variant: ButtonVariant.outlined,
          onPressed: () => onAnswer(AwarenessLevel.notYet),
        ),
      ],
    );
  }
}

class _SoundFocus {
  const _SoundFocus({required this.targetSound, required this.contrastSound});

  final String targetSound;
  final String contrastSound;

  static _SoundFocus from({required String focusArea, required DailyPlan day}) {
    final focus = focusArea.toLowerCase();
    final tip = day.pronunciationTip.toLowerCase();
    final daySource =
        '$tip ${day.word.toLowerCase()} ${day.example.toLowerCase()}';
    final source = '$focus $daySource';

    final wordSound = _soundFromWord(day.word);
    if (wordSound != null) {
      return wordSound;
    }

    final dayPair = _extractPair(daySource);
    if (dayPair != null) {
      return _SoundFocus(targetSound: dayPair.$1, contrastSound: dayPair.$2);
    }

    final focusPair = _extractPair(source);
    if (focusPair != null) {
      return _SoundFocus(
        targetSound: focusPair.$1,
        contrastSound: focusPair.$2,
      );
    }

    bool hasPair(String a, String b) {
      final aMatch = RegExp(
        '(^|[^a-z])${RegExp.escape(a)}([^a-z]|\\u0000)',
      ).hasMatch('$source\\u0000');
      final bMatch = RegExp(
        '(^|[^a-z])${RegExp.escape(b)}([^a-z]|\\u0000)',
      ).hasMatch('$source\\u0000');
      return aMatch && bMatch;
    }

    if (hasPair('v', 'f') || source.contains('v vs f')) {
      return const _SoundFocus(targetSound: 'v', contrastSound: 'f');
    }
    if (hasPair('r', 'l') || source.contains('r vs l')) {
      return const _SoundFocus(targetSound: 'r', contrastSound: 'l');
    }
    if (hasPair('th', 's') || source.contains('th vs s')) {
      return const _SoundFocus(targetSound: 'th', contrastSound: 's');
    }
    if (hasPair('sh', 'ch') || source.contains('sh vs ch')) {
      return const _SoundFocus(targetSound: 'sh', contrastSound: 'ch');
    }

    final first = day.word.isNotEmpty
        ? day.word.substring(0, 1).toLowerCase()
        : 'sound';
    return _SoundFocus(
      targetSound: first,
      contrastSound: _defaultContrastFor(first),
    );
  }

  static _SoundFocus? _soundFromWord(String word) {
    final normalized = word.toLowerCase().trim();
    if (normalized.startsWith('th')) {
      return const _SoundFocus(targetSound: 'th', contrastSound: 's');
    }
    if (normalized.startsWith('sh')) {
      return const _SoundFocus(targetSound: 'sh', contrastSound: 'ch');
    }
    if (normalized.startsWith('ch')) {
      return const _SoundFocus(targetSound: 'ch', contrastSound: 'sh');
    }
    if (normalized.startsWith('ph')) {
      return const _SoundFocus(targetSound: 'f', contrastSound: 'v');
    }
    if (normalized.startsWith('z')) {
      return const _SoundFocus(targetSound: 'z', contrastSound: 's');
    }
    if (normalized.startsWith('s')) {
      return const _SoundFocus(targetSound: 's', contrastSound: 'z');
    }
    if (normalized.startsWith('v')) {
      return const _SoundFocus(targetSound: 'v', contrastSound: 'f');
    }
    if (normalized.startsWith('f')) {
      return const _SoundFocus(targetSound: 'f', contrastSound: 'v');
    }
    if (normalized.startsWith('r')) {
      return const _SoundFocus(targetSound: 'r', contrastSound: 'l');
    }
    if (normalized.startsWith('l')) {
      return const _SoundFocus(targetSound: 'l', contrastSound: 'r');
    }
    return null;
  }

  static (String, String)? _extractPair(String source) {
    final normalized = source.toLowerCase();
    final explicit = RegExp(
      r'\b(th|sh|ch|[a-z])\b\s*(?:vs|versus|and|&|/)\s*\b(th|sh|ch|[a-z])\b',
    ).firstMatch(normalized);
    if (explicit != null) {
      final first = explicit.group(1)!;
      final second = explicit.group(2)!;
      if (first != second) {
        return (first, second);
      }
    }

    if (normalized.contains('v vs f') || normalized.contains('v and f')) {
      return ('v', 'f');
    }
    if (normalized.contains('r vs l') || normalized.contains('r and l')) {
      return ('r', 'l');
    }
    if (normalized.contains('th vs s') || normalized.contains('th and s')) {
      return ('th', 's');
    }
    if (normalized.contains('sh vs ch') || normalized.contains('sh and ch')) {
      return ('sh', 'ch');
    }

    return null;
  }

  static String _defaultContrastFor(String sound) {
    return switch (sound) {
      'v' => 'f',
      'f' => 'v',
      's' => 'z',
      'z' => 's',
      'r' => 'l',
      'l' => 'r',
      'th' => 's',
      'sh' => 'ch',
      'ch' => 'sh',
      _ => 'nearby',
    };
  }
}
