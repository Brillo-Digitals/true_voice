class FeedbackResponse {
  const FeedbackResponse({
    required this.correction,
    required this.improvedSentence,
    required this.explanation,
    required this.encouragement,
    required this.pronunciationReview,
    required this.meaningAccuracyReview,
    required this.naturalUsageReview,
    required this.pronunciationScore,
    required this.meaningAccuracyScore,
    required this.naturalUsageScore,
  });

  final String correction;
  final String improvedSentence;
  final String explanation;
  final String encouragement;
  final String pronunciationReview;
  final String meaningAccuracyReview;
  final String naturalUsageReview;
  final int pronunciationScore;
  final int meaningAccuracyScore;
  final int naturalUsageScore;

  Map<String, dynamic> toMap() {
    return {
      'correction': correction,
      'improvedSentence': improvedSentence,
      'explanation': explanation,
      'encouragement': encouragement,
      'pronunciationReview': pronunciationReview,
      'meaningAccuracyReview': meaningAccuracyReview,
      'naturalUsageReview': naturalUsageReview,
      'pronunciationScore': pronunciationScore,
      'meaningAccuracyScore': meaningAccuracyScore,
      'naturalUsageScore': naturalUsageScore,
    };
  }

  factory FeedbackResponse.fromMap(Map<dynamic, dynamic> map) {
    int safeScore(dynamic value, int fallback) {
      final parsed = (value as num?)?.toInt() ?? fallback;
      if (parsed < 1) {
        return 1;
      }
      if (parsed > 10) {
        return 10;
      }
      return parsed;
    }

    return FeedbackResponse(
      correction: map['correction'] as String? ?? '',
      improvedSentence: map['improvedSentence'] as String? ?? '',
      explanation: map['explanation'] as String? ?? '',
      encouragement: map['encouragement'] as String? ?? '',
      pronunciationReview:
          map['pronunciationReview'] as String? ??
          map['correction'] as String? ??
          '',
      meaningAccuracyReview:
          map['meaningAccuracyReview'] as String? ??
          map['explanation'] as String? ??
          '',
      naturalUsageReview:
          map['naturalUsageReview'] as String? ??
          map['explanation'] as String? ??
          '',
      pronunciationScore: safeScore(map['pronunciationScore'], 6),
      meaningAccuracyScore: safeScore(map['meaningAccuracyScore'], 6),
      naturalUsageScore: safeScore(map['naturalUsageScore'], 6),
    );
  }
}

class FeedbackModel {
  const FeedbackModel({
    required this.sentence,
    required this.aiResponse,
    required this.createdAt,
    this.microInsight,
  });

  final String sentence;
  final FeedbackResponse aiResponse;
  final DateTime createdAt;
  final String? microInsight;

  Map<String, dynamic> toMap() {
    return {
      'sentence': sentence,
      'createdAt': createdAt.toIso8601String(),
      'aiResponse': aiResponse.toMap(),
      'microInsight': microInsight,
    };
  }

  factory FeedbackModel.fromMap(Map<dynamic, dynamic> map) {
    return FeedbackModel(
      sentence: map['sentence'] as String? ?? '',
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      aiResponse: FeedbackResponse.fromMap(
        Map<dynamic, dynamic>.from(map['aiResponse'] as Map? ?? const {}),
      ),
      microInsight: map['microInsight'] as String?,
    );
  }
}
