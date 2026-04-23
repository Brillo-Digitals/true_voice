import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:true_voice/models/daily_plan.dart';
import 'package:true_voice/state/task_progress_provider.dart';
import 'package:true_voice/theme/app_theme.dart';
import 'package:true_voice/widgets/card_container.dart';
import 'package:true_voice/widgets/custom_button.dart';
import 'package:true_voice/widgets/screen_shell.dart';

class WordDetailScreen extends ConsumerWidget {
  const WordDetailScreen({super.key, this.word});

  static const route = '/word-detail';

  final String? word;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(taskProgressProvider);
    final textTheme = Theme.of(context).textTheme;
    final selectedWord = word?.trim();
    final currentDay = selectedWord == null || selectedWord.isEmpty
        ? state.currentDay ??
              const DailyPlan(
                day: 1,
                word: 'Vivid',
                meaning:
                    'Intensely deep or bright; producing powerful, clear images in the mind.',
                example:
                    'She painted a vivid picture of city life, full of colour and motion.',
                pronunciationTip:
                    'Upper teeth rest on your lower lip and let the throat buzz.',
                tasks: ['Speak', 'Write', 'Aware'],
                phonetics: ['V', 'ɪ', 'v', 'ɪd'],
              )
        : _wordPlanFromHistory(state, selectedWord);
    final soundFocus = _SoundFocus.from(
      focusArea: state.currentPlan?.focusArea ?? state.weaknessInput,
      day: currentDay,
    );
    final wrongWord = _wrongWordFor(
      currentDay.word,
      target: soundFocus.targetSound,
      contrast: soundFocus.contrastSound,
    );
    final wordTag = 'word-${currentDay.word.toLowerCase()}-title';

    return ScreenShell(
      title: 'WORD DETAIL',
      showBack: true,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WORD OF THE DAY',
            style: textTheme.labelMedium?.copyWith(
              color: AppColors.accentCoral,
            ),
          ),
          const SizedBox(height: 6),
          Hero(
            tag: wordTag,
            child: Material(
              color: Colors.transparent,
              child: Text(
                currentDay.word,
                style: textTheme.headlineLarge?.copyWith(fontSize: 40),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '/${currentDay.word.toLowerCase()}/ - adjective',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          CardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MEANING', style: textTheme.labelMedium),
                const SizedBox(height: 6),
                Text(currentDay.meaning, style: textTheme.bodyLarge),
              ],
            ),
          ),
          CardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('EXAMPLE SENTENCE', style: textTheme.labelMedium),
                const SizedBox(height: 6),
                Text('"${currentDay.example}"', style: textTheme.bodyLarge),
                const SizedBox(height: 10),
                Text('MORE EXAMPLES', style: textTheme.labelMedium),
                const SizedBox(height: 6),
                ..._moreExamples(currentDay.word).map(
                  (example) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('• $example', style: textTheme.bodyMedium),
                  ),
                ),
              ],
            ),
          ),
          CardContainer(
            backgroundColor: const Color(0xFF0A0A12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PRONUNCIATION BREAKDOWN',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.accentCoral,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Target sound: ${soundFocus.targetSound.toUpperCase()} and common confusion: ${soundFocus.contrastSound.toUpperCase()}.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  children: currentDay.phonetics
                      .map(
                        (segment) => _PhonemeTag(
                          segment,
                          active: segment.toLowerCase().contains(
                            soundFocus.targetSound.toLowerCase(),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF12121C),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'The ${soundFocus.targetSound.toUpperCase()} sound rule',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        currentDay.pronunciationTip,
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          CardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('RELATABLE USE', style: textTheme.labelMedium),
                const SizedBox(height: 6),
                ..._relatableExamples(currentDay.word).map(
                  (example) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('• $example', style: textTheme.bodyMedium),
                  ),
                ),
              ],
            ),
          ),
          CardContainer(
            leadingAccent: AppColors.accentCoral,
            backgroundColor: const Color(0xFF0F0A09),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'COMMON MISTAKE',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.accentCoral,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'x "$wrongWord"',
                  style: textTheme.titleMedium?.copyWith(
                    color: const Color(0xFFFF4444),
                  ),
                ),
                Text(
                  'check "${currentDay.word.toLowerCase()}"',
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.accentLime,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Compare mouth position, airflow, and voicing between both sounds.',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          CustomButton(
            label: 'Go to Today\'s Tasks',
            onPressed: () => Navigator.pushNamed(context, '/tasks'),
            icon: Icons.arrow_forward_rounded,
          ),
        ],
      ),
    );
  }
}

DailyPlan _wordPlanFromHistory(AppState state, String word) {
  final matched = state.currentPlan?.days.where(
    (day) => day.word.toLowerCase() == word.toLowerCase(),
  );
  final day = matched != null && matched.isNotEmpty ? matched.first : null;

  if (day != null) {
    return day;
  }

  final sound = _defaultSound(word);
  return DailyPlan(
    day: 1,
    word: word,
    meaning: '$word is a practice word from your learning history.',
    example: 'I said $word clearly during today\'s practice.',
    pronunciationTip:
        'Focus on the ${sound.toUpperCase()} sound and stay slow.',
    tasks: ['Speak', 'Write', 'Aware'],
    phonetics: [sound],
  );
}

List<String> _moreExamples(String word) {
  final lower = word.toLowerCase();
  return [
    'The teacher asked me to repeat "$word" twice.',
    'I used "$word" in a simple sentence before breakfast.',
    'Saying "$lower" slowly helped me notice the sound.',
  ];
}

List<String> _relatableExamples(String word) {
  final lower = word.toLowerCase();
  return [
    'Use "$lower" when speaking to a friend about your day.',
    'Try "$lower" while reading aloud from a book or article.',
    'Record yourself saying "$lower" like you would in a real conversation.',
  ];
}

String _defaultSound(String word) {
  final normalized = word.toLowerCase();
  if (normalized.startsWith('th')) return 'th';
  if (normalized.startsWith('sh')) return 'sh';
  if (normalized.startsWith('ch')) return 'ch';
  if (normalized.contains('v') || normalized.contains('f')) return 'v/f';
  if (normalized.contains('r')) return 'r';
  if (normalized.contains('l')) return 'l';
  return normalized.isNotEmpty ? normalized[0] : 'sound';
}

class _PhonemeTag extends StatelessWidget {
  const _PhonemeTag(this.value, {this.active = false});

  final String value;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF1F0D08) : AppColors.bgElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: active ? AppColors.accentCoral : Colors.transparent,
        ),
      ),
      child: Text(
        value,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: active ? AppColors.accentCoral : AppColors.textPrimary,
        ),
      ),
    );
  }
}

String _wrongWordFor(
  String word, {
  required String target,
  required String contrast,
}) {
  final normalized = word.toLowerCase();
  final targetLower = target.toLowerCase();
  final contrastLower = contrast.toLowerCase();

  if (normalized.startsWith(targetLower) &&
      normalized.length > targetLower.length) {
    return contrastLower + normalized.substring(targetLower.length);
  }
  return contrastLower + normalized;
}

class _SoundFocus {
  const _SoundFocus({required this.targetSound, required this.contrastSound});

  final String targetSound;
  final String contrastSound;

  static _SoundFocus from({required String focusArea, required DailyPlan day}) {
    final source =
        '${focusArea.toLowerCase()} ${day.word.toLowerCase()} ${day.pronunciationTip.toLowerCase()} ${day.example.toLowerCase()}';

    if (day.word.toLowerCase().startsWith('z')) {
      return const _SoundFocus(targetSound: 'z', contrastSound: 's');
    }
    if (day.word.toLowerCase().startsWith('s')) {
      return const _SoundFocus(targetSound: 's', contrastSound: 'z');
    }
    if (day.word.toLowerCase().startsWith('v')) {
      return const _SoundFocus(targetSound: 'v', contrastSound: 'f');
    }
    if (day.word.toLowerCase().startsWith('f')) {
      return const _SoundFocus(targetSound: 'f', contrastSound: 'v');
    }
    if (day.word.toLowerCase().startsWith('r')) {
      return const _SoundFocus(targetSound: 'r', contrastSound: 'l');
    }
    if (day.word.toLowerCase().startsWith('l')) {
      return const _SoundFocus(targetSound: 'l', contrastSound: 'r');
    }
    if (day.word.toLowerCase().startsWith('th')) {
      return const _SoundFocus(targetSound: 'th', contrastSound: 's');
    }
    if (day.word.toLowerCase().startsWith('sh')) {
      return const _SoundFocus(targetSound: 'sh', contrastSound: 'ch');
    }
    if (day.word.toLowerCase().startsWith('ch')) {
      return const _SoundFocus(targetSound: 'ch', contrastSound: 'sh');
    }

    final explicit = RegExp(
      r'\b(th|sh|ch|[a-z])\b\s*(?:vs|versus|and|&)\s*\b(th|sh|ch|[a-z])\b',
    ).firstMatch(source);
    if (explicit != null && explicit.group(1) != explicit.group(2)) {
      return _SoundFocus(
        targetSound: explicit.group(1)!,
        contrastSound: explicit.group(2)!,
      );
    }

    if (day.phonetics.isNotEmpty) {
      final first = day.phonetics.first.toLowerCase().replaceAll(
        RegExp(r'[^a-z]'),
        '',
      );
      if (first.isNotEmpty) {
        return _SoundFocus(
          targetSound: first,
          contrastSound: _defaultContrast(first),
        );
      }
    }

    final firstChar = day.word.isNotEmpty ? day.word[0].toLowerCase() : 'sound';
    return _SoundFocus(
      targetSound: firstChar,
      contrastSound: _defaultContrast(firstChar),
    );
  }

  static String _defaultContrast(String sound) {
    return switch (sound) {
      'z' => 's',
      's' => 'z',
      'v' => 'f',
      'f' => 'v',
      'r' => 'l',
      'l' => 'r',
      'th' => 's',
      'sh' => 'ch',
      'ch' => 'sh',
      _ => 'nearby',
    };
  }
}
