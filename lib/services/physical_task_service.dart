import 'dart:math';

import 'package:true_voice/models/task_progress_model.dart';

class PhysicalTaskService {
  const PhysicalTaskService();

  List<PhysicalTaskItem> generatePhysicalTasks({
    required String word,
    required String weakness,
    required int userLevel,
  }) {
    final normalizedWord = word.trim();
    if (normalizedWord.isEmpty) {
      return const [];
    }

    final targetSound = resolveTargetSound(
      word: normalizedWord,
      weakness: weakness,
    );
    final level = userLevel.clamp(1, 10);
    final taskCount = level >= 6 ? 4 : 3;
    final tasks = <PhysicalTaskItem>[
      PhysicalTaskItem(
        id: 'speak_repeat',
        title:
            'Repeat "$normalizedWord" aloud 5 times with clear articulation.',
        category: PhysicalTaskCategory.speak,
        done: false,
      ),
      PhysicalTaskItem(
        id: 'mirror_practice',
        title:
            'Practice the ${targetSound.toUpperCase()} sound in a mirror for 2 minutes.',
        category: PhysicalTaskCategory.speak,
        done: false,
      ),
      PhysicalTaskItem(
        id: 'write_sentences',
        title: 'Write 3 short sentences using "$normalizedWord" correctly.',
        category: PhysicalTaskCategory.grammar,
        done: false,
      ),
      PhysicalTaskItem(
        id: 'real_life_usage',
        title: 'Use "$normalizedWord" once in a real conversation today.',
        category: PhysicalTaskCategory.realLife,
        done: false,
      ),
      PhysicalTaskItem(
        id: 'confidence_recording',
        title:
            'Record a 20-second voice note saying "$normalizedWord" clearly.',
        category: PhysicalTaskCategory.realLife,
        done: false,
      ),
      PhysicalTaskItem(
        id: 'contrast_awareness',
        title:
            'Say "$normalizedWord" and its tricky sound pair slowly, then compare them.',
        category: PhysicalTaskCategory.speak,
        done: false,
      ),
    ];

    tasks.shuffle(Random(normalizedWord.length + level + targetSound.length));
    return tasks.take(taskCount).toList();
  }

  String resolveTargetSound({required String word, required String weakness}) {
    final normalizedWord = word.toLowerCase();
    final normalizedWeakness = weakness.toLowerCase();

    final checks = <MapEntry<RegExp, String>>[
      MapEntry(RegExp(r'\bth\b'), 'th'),
      MapEntry(RegExp(r'\bsh\b'), 'sh'),
      MapEntry(RegExp(r'\bch\b'), 'ch'),
      MapEntry(RegExp(r'\bv\b|\bf\b'), 'v/f'),
      MapEntry(RegExp(r'\br\b'), 'r'),
      MapEntry(RegExp(r'\bl\b'), 'l'),
    ];

    for (final entry in checks) {
      if (entry.key.hasMatch(normalizedWord) ||
          entry.key.hasMatch(normalizedWeakness)) {
        return entry.value;
      }
    }

    if (normalizedWord.startsWith('th') || normalizedWeakness.contains('th')) {
      return 'th';
    }
    if (normalizedWord.startsWith('sh') || normalizedWeakness.contains('sh')) {
      return 'sh';
    }
    if (normalizedWord.startsWith('ch') || normalizedWeakness.contains('ch')) {
      return 'ch';
    }
    if (normalizedWord.contains('v') ||
        normalizedWord.contains('f') ||
        normalizedWeakness.contains('v') ||
        normalizedWeakness.contains('f')) {
      return 'v/f';
    }
    if (normalizedWord.contains('r') || normalizedWeakness.contains('r')) {
      return 'r';
    }
    if (normalizedWord.contains('l') || normalizedWeakness.contains('l')) {
      return 'l';
    }

    if (normalizedWord.isNotEmpty) {
      return normalizedWord.substring(0, 1);
    }

    return 'sound';
  }

  String targetPairHint(String targetSound) {
    return switch (targetSound) {
      'th' => 's',
      'sh' => 'ch',
      'ch' => 'sh',
      'v/f' => 'f',
      'r' => 'l',
      'l' => 'r',
      _ => 'target',
    };
  }
}
