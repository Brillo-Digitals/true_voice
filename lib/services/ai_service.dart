import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:true_voice/models/daily_plan.dart';
import 'package:true_voice/models/feedback_model.dart';
import 'package:true_voice/models/learning_level.dart';
import 'package:true_voice/models/learning_mode.dart';
import 'package:true_voice/models/plan_model.dart';

class AiService {
  const AiService({
    this.baseUrl,
    this.apiKey,
    this.models = const [
      'openai/gpt-4o-mini',
      'openai/gpt-oss-120b:free',
      'nvidia/nemotron-3-super-120b-a12b:free',
    ],
    this.siteUrl,
    this.appName,
    http.Client? client,
  }) : _client = client;

  final String? baseUrl;
  final String? apiKey;
  final List<String> models;
  final String? siteUrl;
  final String? appName;
  final http.Client? _client;

  bool get _hasRemoteEndpoint =>
      baseUrl != null &&
      baseUrl!.isNotEmpty &&
      apiKey != null &&
      apiKey!.isNotEmpty;

  bool get _isOpenRouter =>
      baseUrl != null && baseUrl!.toLowerCase().contains('openrouter.ai');

  Future<http.Response> _post(
    Uri uri, {
    required Map<String, String> headers,
    required Object? body,
  }) {
    final client = _client;
    if (client != null) {
      return client.post(uri, headers: headers, body: body);
    }
    return http.post(uri, headers: headers, body: body);
  }

  Future<PlanModel> generateChallengePlan({
    required LearningMode mode,
    required LearningLevel learningLevel,
    required String weaknessInput,
  }) async {
    await Future.delayed(const Duration(milliseconds: 900));

    if (_hasRemoteEndpoint) {
      try {
        if (_isOpenRouter) {
          final plan = await _generatePlanWithOpenRouter(
            mode: mode,
            learningLevel: learningLevel,
            weaknessInput: weaknessInput,
          );
          if (plan != null) {
            return plan;
          }
        } else {
          final response = await _post(
            Uri.parse('$baseUrl/challenge-plan'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode({
              'selectedMode': mode.storageValue,
              'learningLevel': learningLevel.storageValue,
              'weaknessInput': weaknessInput,
            }),
          );

          if (response.statusCode >= 200 && response.statusCode < 300) {
            final map = jsonDecode(response.body) as Map<String, dynamic>;
            return PlanModel.fromMap(map);
          }
        }
      } catch (_) {
        // Fall back to deterministic mock output.
      }
    }

    return _mockPlan(
      mode: mode,
      learningLevel: learningLevel,
      weaknessInput: weaknessInput,
    );
  }

  Future<FeedbackModel> generateFeedback({
    required String sentence,
    required String weakness,
    required String todayWord,
    required LearningMode learningMode,
    required LearningLevel learningLevel,
  }) async {
    await Future.delayed(const Duration(milliseconds: 700));

    if (_hasRemoteEndpoint) {
      try {
        if (_isOpenRouter) {
          final feedback = await _generateFeedbackWithOpenRouter(
            sentence: sentence,
            weakness: weakness,
            todayWord: todayWord,
            learningMode: learningMode,
            learningLevel: learningLevel,
          );
          if (feedback != null) {
            return feedback;
          }
        } else {
          final response = await _post(
            Uri.parse('$baseUrl/feedback'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode({
              'sentence': sentence,
              'weakness': weakness,
              'todayWord': todayWord,
              'learningMode': learningMode.storageValue,
              'learningLevel': learningLevel.storageValue,
            }),
          );

          if (response.statusCode >= 200 && response.statusCode < 300) {
            final map = jsonDecode(response.body) as Map<String, dynamic>;
            return FeedbackModel.fromMap(map);
          }
        }
      } catch (_) {
        // Fall back to mock feedback.
      }
    }

    return _mockFeedback(
      sentence: sentence,
      weakness: weakness,
      learningMode: learningMode,
      learningLevel: learningLevel,
    );
  }

  Future<PlanModel?> _generatePlanWithOpenRouter({
    required LearningMode mode,
    required LearningLevel learningLevel,
    required String weaknessInput,
  }) async {
    final endpoint = Uri.parse(baseUrl!);
    final isGeneralMode = mode == LearningMode.general;
    final taskShape = isGeneralMode
        ? '["Pronounce","Meaning","Use"]'
        : '["Speak","Write","Aware"]';
    final modeInstruction = isGeneralMode
        ? 'For each day, design a mini vocabulary lesson: pronunciation coaching, simple meaning explanation, and natural sentence usage.'
        : 'Keep each day focused on pronunciation correction and confidence-building speaking practice.';
    final levelInstruction = isGeneralMode
        ? switch (learningLevel) {
            LearningLevel.beginner =>
              'Use common high-frequency words, short meanings, and simple examples.',
            LearningLevel.intermediate =>
              'Use moderately advanced words used in study/work contexts with clear but richer meanings and examples.',
            LearningLevel.expert =>
              'Use advanced, nuanced vocabulary with precise definitions and sophisticated natural examples.',
          }
        : '';
    for (final model in models) {
      final response = await _post(
        endpoint,
        headers: _openRouterHeaders(),
        body: jsonEncode({
          'model': model,
          'temperature': 0.4,
          'messages': [
            {
              'role': 'system',
              'content':
                  'You are an English speaking coach. Return only valid JSON. No markdown fences.',
            },
            {
              'role': 'user',
              'content':
                  'Create a 7-day speaking challenge plan focused on the requested weakness. '
                  'Output JSON with keys: focusArea (string), duration (int), generatedAt (ISO datetime), '
                  'days (array of 7 items). Each day item must include: day (1-7 int), word, meaning, example, '
                  'pronunciationTip, tasks (array with exactly $taskShape), phonetics (array of strings). '
                  'All 7 words must be unique and practical for daily conversation. Avoid repeating the same word or theme text. '
                  '$modeInstruction '
                  '$levelInstruction '
                  'User mode: ${mode.storageValue}. Weakness: ${weaknessInput.trim()}.',
            },
          ],
          'response_format': {'type': 'json_object'},
        }),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        continue;
      }

      final parsed = _parseOpenRouterContentAsMap(response.body);
      if (parsed == null) {
        continue;
      }

      return PlanModel.fromMap(parsed);
    }

    return null;
  }

  Future<FeedbackModel?> _generateFeedbackWithOpenRouter({
    required String sentence,
    required String weakness,
    required String todayWord,
    required LearningMode learningMode,
    required LearningLevel learningLevel,
  }) async {
    final endpoint = Uri.parse(baseUrl!);
    for (final model in models) {
      final response = await _post(
        endpoint,
        headers: _openRouterHeaders(),
        body: jsonEncode({
          'model': model,
          'temperature': 0.3,
          'messages': [
            {
              'role': 'system',
              'content':
                  'You are an English pronunciation and writing coach. Return only valid JSON. No markdown fences.',
            },
            {
              'role': 'user',
              'content':
                  'Review this learner sentence for pronunciation-related mistakes and clarity. '
                  'Return JSON with keys exactly: sentence, createdAt (ISO datetime), aiResponse, microInsight. '
                  'aiResponse must contain: correction, improvedSentence, explanation, encouragement, pronunciationReview, meaningAccuracyReview, naturalUsageReview, pronunciationScore, meaningAccuracyScore, naturalUsageScore. '
                  'Each score must be an integer from 1 to 10. '
                  'meaningAccuracyReview should evaluate whether the sentence meaning fits today\'s word. '
                  'naturalUsageReview should evaluate whether the sentence sounds natural for real conversation. '
                  'microInsight must be one short coaching tip, max one sentence. '
                  "Weakness focus: ${weakness.trim()}. Today's word: ${todayWord.trim()}. Learning mode: ${learningMode.storageValue}. Level: ${learningLevel.storageValue}. Sentence: ${sentence.trim()}.",
            },
          ],
          'response_format': {'type': 'json_object'},
        }),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        continue;
      }

      final parsed = _parseOpenRouterContentAsMap(response.body);
      if (parsed == null) {
        continue;
      }

      return FeedbackModel.fromMap(parsed);
    }

    return null;
  }

  Map<String, String> _openRouterHeaders() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiKey',
    };

    if (siteUrl != null && siteUrl!.isNotEmpty) {
      headers['HTTP-Referer'] = siteUrl!;
    }
    if (appName != null && appName!.isNotEmpty) {
      headers['X-Title'] = appName!;
    }
    return headers;
  }

  Map<String, dynamic>? _parseOpenRouterContentAsMap(String rawBody) {
    try {
      final envelope = jsonDecode(rawBody) as Map<String, dynamic>;
      final choices = envelope['choices'] as List?;
      if (choices == null || choices.isEmpty) {
        return null;
      }
      final firstChoice = choices.first as Map<String, dynamic>;
      final message = firstChoice['message'] as Map<String, dynamic>?;
      final content = message?['content'];
      final text = _contentToText(content)?.trim();
      if (text == null || text.isEmpty) {
        return null;
      }
      final decoded = jsonDecode(text);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  String? _contentToText(dynamic content) {
    if (content is String) {
      return content;
    }
    if (content is List) {
      final parts = <String>[];
      for (final item in content) {
        if (item is Map && item['type'] == 'text' && item['text'] is String) {
          parts.add(item['text'] as String);
        }
      }
      if (parts.isNotEmpty) {
        return parts.join('\n');
      }
    }
    return null;
  }

  PlanModel _mockPlan({
    required LearningMode mode,
    required LearningLevel learningLevel,
    required String weaknessInput,
  }) {
    final weakness = weaknessInput.trim();
    final focusArea = mode == LearningMode.specific
        ? (weakness.isEmpty ? 'Pronunciation Fundamentals' : weakness)
        : 'Pronunciation + Vocabulary Builder (${learningLevel.label})';
    final lower = weakness.toLowerCase();

    final template = switch (true) {
      _ when lower.contains('v') && lower.contains('f') => _vVsFTemplate,
      _ when lower.contains('r') && lower.contains('l') => _rVsLTemplate,
      _ when lower.contains('th') && lower.contains('s') => _thVsSTemplate,
      _ when lower.contains('sh') && lower.contains('ch') => _shVsChTemplate,
      _ => switch (learningLevel) {
        LearningLevel.beginner => _generalBeginnerTemplate,
        LearningLevel.intermediate => _generalIntermediateTemplate,
        LearningLevel.expert => _generalExpertTemplate,
      },
    };

    final days = List<DailyPlan>.generate(7, (index) {
      final base = template[index % template.length];
      return DailyPlan(
        day: index + 1,
        word: base.word,
        meaning: base.meaning,
        example: base.example,
        pronunciationTip: base.pronunciationTip,
        tasks: base.tasks,
        phonetics: base.phonetics,
      );
    });

    return PlanModel(
      focusArea: focusArea,
      duration: 7,
      generatedAt: DateTime.now(),
      days: days,
    );
  }

  FeedbackModel _mockFeedback({
    required String sentence,
    required String weakness,
    required LearningMode learningMode,
    required LearningLevel learningLevel,
  }) {
    final lowerWeakness = weakness.toLowerCase();
    final hasSentence = sentence.trim().isNotEmpty;

    final focus = switch (true) {
      _ when lowerWeakness.contains('v') && lowerWeakness.contains('f') =>
        'V and F distinction',
      _ when lowerWeakness.contains('r') && lowerWeakness.contains('l') =>
        'R and L distinction',
      _ when lowerWeakness.contains('th') && lowerWeakness.contains('s') =>
        'TH and S distinction',
      _ when lowerWeakness.contains('sh') && lowerWeakness.contains('ch') =>
        'SH and CH distinction',
      _ =>
        weakness.trim().isEmpty
            ? 'clear pronunciation and fluency'
            : weakness.trim(),
    };

    final corrected = hasSentence
        ? sentence.trim()
        : 'I practiced my target sounds slowly and clearly today.';

    return FeedbackModel(
      sentence: sentence,
      createdAt: DateTime.now(),
      aiResponse: FeedbackResponse(
        correction:
            'Focus on $focus while keeping your sentence natural and clear.',
        improvedSentence: corrected,
        explanation:
            'Good effort. Keep your pace slower, exaggerate the target sound briefly, and compare it against its confusable pair.',
        encouragement:
            'You are building strong speaking habits. A few focused repetitions daily will make this sound automatic.',
        pronunciationReview:
            'Your target sounds are understandable. Slow down around the tricky consonants to sharpen articulation.',
        meaningAccuracyReview: learningMode == LearningMode.general
            ? 'You used the word close to its intended meaning. Keep the sentence centered on the core definition.'
            : 'Your sentence meaning is mostly clear and supports your speaking goal.',
        naturalUsageReview: learningLevel == LearningLevel.expert
            ? 'The sentence is fairly natural. Refine tone and register so it sounds polished in formal and informal contexts.'
            : 'The sentence is natural for daily conversation. Keep practicing with different contexts.',
        pronunciationScore: 7,
        meaningAccuracyScore: learningMode == LearningMode.general ? 7 : 6,
        naturalUsageScore: learningLevel == LearningLevel.expert ? 6 : 7,
      ),
      microInsight: 'Slow down slightly when you say the tricky sound.',
    );
  }

  static const List<DailyPlan> _vVsFTemplate = [
    DailyPlan(
      day: 1,
      word: 'Vivid',
      meaning: 'Intensely bright or clear.',
      example: 'She painted a vivid picture of city life.',
      pronunciationTip:
          'Upper teeth touch lower lip and your throat vibrates for V.',
      tasks: ['Speak', 'Write', 'Aware'],
      phonetics: ['V', 'ɪ', 'v', 'ɪd'],
    ),
    DailyPlan(
      day: 2,
      word: 'Vocal',
      meaning: 'Expressing opinions openly.',
      example: 'He became vocal about the new plan.',
      pronunciationTip: 'Keep the V voiced; do not whisper it like F.',
      tasks: ['Speak', 'Write', 'Aware'],
      phonetics: ['V', 'oʊ', 'k', 'əl'],
    ),
    DailyPlan(
      day: 3,
      word: 'Verify',
      meaning: 'Check that something is true.',
      example: 'Please verify the details before sending.',
      pronunciationTip: 'Feel the buzz immediately at the first sound.',
      tasks: ['Speak', 'Write', 'Aware'],
      phonetics: ['V', 'er', 'ɪ', 'f', 'aɪ'],
    ),
  ];

  static const List<DailyPlan> _rVsLTemplate = [
    DailyPlan(
      day: 1,
      word: 'River',
      meaning: 'A large natural stream of water.',
      example: 'The river runs behind our school.',
      pronunciationTip:
          'For R, keep tongue off the alveolar ridge and round lips slightly.',
      tasks: ['Speak', 'Write', 'Aware'],
      phonetics: ['R', 'ɪ', 'v', 'ər'],
    ),
    DailyPlan(
      day: 2,
      word: 'Light',
      meaning: 'Brightness from a source.',
      example: 'The light in this room is warm.',
      pronunciationTip:
          'For L, touch tongue tip to the ridge behind upper teeth.',
      tasks: ['Speak', 'Write', 'Aware'],
      phonetics: ['L', 'aɪ', 't'],
    ),
    DailyPlan(
      day: 3,
      word: 'Really',
      meaning: 'In fact or truly.',
      example: 'I really liked your last presentation.',
      pronunciationTip:
          'Contrast re- and le- slowly to train tongue placement.',
      tasks: ['Speak', 'Write', 'Aware'],
      phonetics: ['R', 'ɪ', 'ə', 'l', 'i'],
    ),
  ];

  static const List<DailyPlan> _thVsSTemplate = [
    DailyPlan(
      day: 1,
      word: 'Think',
      meaning: 'Use the mind to consider something.',
      example: 'Think before you answer the question.',
      pronunciationTip:
          'For TH, put tongue lightly between teeth with soft airflow.',
      tasks: ['Speak', 'Write', 'Aware'],
      phonetics: ['TH', 'ɪ', 'ŋ', 'k'],
    ),
    DailyPlan(
      day: 2,
      word: 'Sense',
      meaning: 'A feeling of meaning or understanding.',
      example: 'That sentence makes perfect sense.',
      pronunciationTip:
          'For S, keep tongue behind teeth and direct narrow airflow.',
      tasks: ['Speak', 'Write', 'Aware'],
      phonetics: ['S', 'e', 'n', 's'],
    ),
    DailyPlan(
      day: 3,
      word: 'Theory',
      meaning: 'A system of ideas.',
      example: 'Her theory was easy to follow.',
      pronunciationTip: 'Start with a clean TH, then relax into the vowel.',
      tasks: ['Speak', 'Write', 'Aware'],
      phonetics: ['TH', 'ɪ', 'ə', 'r', 'i'],
    ),
  ];

  static const List<DailyPlan> _shVsChTemplate = [
    DailyPlan(
      day: 1,
      word: 'Share',
      meaning: 'Give a portion to others.',
      example: 'Please share your idea with the team.',
      pronunciationTip: 'SH is a long smooth sound; lips are rounded.',
      tasks: ['Speak', 'Write', 'Aware'],
      phonetics: ['SH', 'eə', 'r'],
    ),
    DailyPlan(
      day: 2,
      word: 'Change',
      meaning: 'Make something different.',
      example: 'Small habits can change your speech quickly.',
      pronunciationTip: 'CH starts as a stop then releases into SH.',
      tasks: ['Speak', 'Write', 'Aware'],
      phonetics: ['CH', 'eɪ', 'n', 'j'],
    ),
    DailyPlan(
      day: 3,
      word: 'Champion',
      meaning: 'A winner or strong supporter.',
      example: 'She is a champion of clear communication.',
      pronunciationTip: 'Explode the CH gently before continuing.',
      tasks: ['Speak', 'Write', 'Aware'],
      phonetics: ['CH', 'a', 'm', 'p', 'i', 'ə', 'n'],
    ),
  ];

  static const List<DailyPlan> _generalBeginnerTemplate = [
    DailyPlan(
      day: 1,
      word: 'Clarity',
      meaning: 'The quality of being clear.',
      example: 'Clarity helps people trust your message.',
      pronunciationTip: 'Speak each syllable clearly before speeding up.',
      tasks: ['Pronounce', 'Meaning', 'Use'],
      phonetics: ['K', 'l', 'e', 'r', 'ə', 't', 'i'],
    ),
    DailyPlan(
      day: 2,
      word: 'Rhythm',
      meaning: 'A regular pattern of sounds.',
      example: 'Your rhythm improves with daily repetition.',
      pronunciationTip: 'Keep a steady beat while speaking your sentence.',
      tasks: ['Pronounce', 'Meaning', 'Use'],
      phonetics: ['R', 'ɪ', 'ð', 'əm'],
    ),
    DailyPlan(
      day: 3,
      word: 'Pronounce',
      meaning: 'Make the sound of a word.',
      example: 'Pronounce each final consonant with confidence.',
      pronunciationTip: 'Finish word endings cleanly instead of dropping them.',
      tasks: ['Pronounce', 'Meaning', 'Use'],
      phonetics: ['P', 'r', 'ə', 'n', 'aʊ', 'n', 's'],
    ),
  ];

  static const List<DailyPlan> _generalIntermediateTemplate = [
    DailyPlan(
      day: 1,
      word: 'Concise',
      meaning: 'Expressing much in few words without losing meaning.',
      example: 'Her concise summary made the meeting easier to follow.',
      pronunciationTip:
          'Stress the second syllable: con-CISE. Keep the final S voiced softly.',
      tasks: ['Pronounce', 'Meaning', 'Use'],
      phonetics: ['K', 'ə', 'n', 's', 'aɪ', 's'],
    ),
    DailyPlan(
      day: 2,
      word: 'Context',
      meaning: 'The situation that explains why something is said or done.',
      example: 'Your sentence sounds clearer when listeners know the context.',
      pronunciationTip:
          'Hit the first syllable strongly: CON-text, then finish with a crisp T.',
      tasks: ['Pronounce', 'Meaning', 'Use'],
      phonetics: ['K', 'ɒ', 'n', 't', 'e', 'k', 's', 't'],
    ),
    DailyPlan(
      day: 3,
      word: 'Nuance',
      meaning: 'A subtle difference in meaning, tone, or expression.',
      example: 'Her tone added nuance to what seemed like a simple sentence.',
      pronunciationTip:
          'Say NOO-ance smoothly and avoid flattening the second syllable.',
      tasks: ['Pronounce', 'Meaning', 'Use'],
      phonetics: ['N', 'uː', 'ɑː', 'n', 's'],
    ),
  ];

  static const List<DailyPlan> _generalExpertTemplate = [
    DailyPlan(
      day: 1,
      word: 'Eloquent',
      meaning: 'Fluent, persuasive, and graceful in speech or writing.',
      example:
          'Her eloquent response shifted the room from doubt to agreement.',
      pronunciationTip:
          'Stress the first syllable: EL-o-quent, and keep all syllables distinct.',
      tasks: ['Pronounce', 'Meaning', 'Use'],
      phonetics: ['E', 'l', 'ə', 'k', 'w', 'ə', 'n', 't'],
    ),
    DailyPlan(
      day: 2,
      word: 'Pragmatic',
      meaning: 'Dealing with things sensibly and realistically to get results.',
      example:
          'A pragmatic tone made his proposal both ambitious and believable.',
      pronunciationTip:
          'Stress the second syllable: prag-MAT-ic; keep the ending crisp.',
      tasks: ['Pronounce', 'Meaning', 'Use'],
      phonetics: ['P', 'r', 'æ', 'g', 'm', 'æ', 't', 'ɪ', 'k'],
    ),
    DailyPlan(
      day: 3,
      word: 'Articulate',
      meaning: 'Able to express ideas clearly and effectively with precision.',
      example:
          'She articulated a complex viewpoint without losing the audience.',
      pronunciationTip:
          'Say ar-TIC-u-late and release each syllable instead of rushing.',
      tasks: ['Pronounce', 'Meaning', 'Use'],
      phonetics: ['ɑː', 'r', 't', 'ɪ', 'k', 'j', 'ə', 'l', 'eɪ', 't'],
    ),
  ];
}
