import 'daily_plan.dart';

class PlanModel {
  const PlanModel({
    required this.focusArea,
    required this.duration,
    required this.days,
    required this.generatedAt,
  });

  final String focusArea;
  final int duration;
  final List<DailyPlan> days;
  final DateTime generatedAt;

  DailyPlan? dayAt(int index) {
    if (index < 0 || index >= days.length) {
      return null;
    }
    return days[index];
  }

  Map<String, dynamic> toMap() {
    return {
      'focusArea': focusArea,
      'duration': duration,
      'generatedAt': generatedAt.toIso8601String(),
      'days': days.map((day) => day.toMap()).toList(),
    };
  }

  factory PlanModel.fromMap(Map<dynamic, dynamic> map) {
    return PlanModel(
      focusArea: map['focusArea'] as String? ?? 'Pronunciation Focus',
      duration: (map['duration'] as num?)?.toInt() ?? 7,
      generatedAt: DateTime.tryParse(map['generatedAt'] as String? ?? '') ??
          DateTime.now(),
      days: (map['days'] as List? ?? const [])
          .map((dynamic item) => DailyPlan.fromMap(Map<dynamic, dynamic>.from(item as Map)))
          .toList(),
    );
  }
}
