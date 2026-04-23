import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:true_voice/models/feedback_model.dart';
import 'package:true_voice/models/learning_level.dart';
import 'package:true_voice/models/learning_mode.dart';
import 'package:true_voice/models/plan_model.dart';
import 'package:true_voice/models/task_progress_model.dart';
import 'package:true_voice/models/user_model.dart';

class AppRepository {
  AppRepository._();

  static final AppRepository instance = AppRepository._();

  static const String _userBoxName = 'user_box';
  static const String _planBoxName = 'plan_box';
  static const String _progressBoxName = 'progress_box';
  static const String _feedbackBoxName = 'feedback_box';

  static const String _currentKey = 'current';

  Box<dynamic>? _userBox;
  Box<dynamic>? _planBox;
  Box<dynamic>? _progressBox;
  Box<dynamic>? _feedbackBox;

  Future<void> initialize() async {
    await _initializeHiveStorage();
    _userBox = await Hive.openBox<dynamic>(_userBoxName);
    _planBox = await Hive.openBox<dynamic>(_planBoxName);
    _progressBox = await Hive.openBox<dynamic>(_progressBoxName);
    _feedbackBox = await Hive.openBox<dynamic>(_feedbackBoxName);

    if (!hasUser) {
      await saveUser(
        UserModel(
          name: 'User',
          mode: LearningMode.general,
          learningLevel: LearningLevel.beginner,
          weaknessInput: '',
          streak: 0,
          bestStreak: 0,
          startDate: DateTime.now(),
        ),
      );
    }
  }

  Future<void> _initializeHiveStorage() async {
    try {
      await Hive.initFlutter();
      return;
    } catch (error) {
      // On some Android devices/path_provider combinations, JNI loading can fail.
      // Fallback to a Dart-IO safe temp directory so startup doesn't crash.
      final fallbackPath = Directory(
        '${Directory.systemTemp.path}${Platform.pathSeparator}true_voice_hive',
      ).path;
      await Directory(fallbackPath).create(recursive: true);
      Hive.init(fallbackPath);
      debugPrint('Hive.initFlutter failed, using fallback path: $fallbackPath');
      debugPrint('Hive init error: $error');
    }
  }

  bool get hasPlan => _planBox?.get(_currentKey) is Map;

  bool get hasUser => _userBox?.get(_currentKey) is Map;

  UserModel loadUser() {
    final raw = _userBox?.get(_currentKey);
    if (raw is Map) {
      return UserModel.fromMap(raw);
    }

    return UserModel(
      name: 'User',
      mode: LearningMode.general,
      learningLevel: LearningLevel.beginner,
      weaknessInput: '',
      streak: 0,
      bestStreak: 0,
      startDate: DateTime.now(),
    );
  }

  Future<void> saveUser(UserModel user) async {
    await _userBox?.put(_currentKey, user.toMap());
  }

  PlanModel? loadPlan() {
    final raw = _planBox?.get(_currentKey);
    if (raw is Map) {
      return PlanModel.fromMap(raw);
    }
    return null;
  }

  Future<void> savePlan(PlanModel plan) async {
    await _planBox?.put(_currentKey, plan.toMap());
  }

  Future<void> clearPlan() async {
    await _planBox?.delete(_currentKey);
  }

  TaskProgressModel loadTaskProgress(DateTime date) {
    final key = dateKey(date);
    final raw = _progressBox?.get(key);
    if (raw is Map) {
      return TaskProgressModel.fromMap(raw);
    }
    return TaskProgressModel.empty(date);
  }

  List<TaskProgressModel> loadAllProgress() {
    return _progressBox?.values
            .whereType<Map>()
            .map(TaskProgressModel.fromMap)
            .toList() ??
        [];
  }

  Set<String> completedDateKeys() {
    return _progressBox?.values
            .whereType<Map>()
            .map(TaskProgressModel.fromMap)
            .where((progress) => progress.isComplete)
            .map((progress) => dateKey(progress.date))
            .toSet() ??
        {};
  }

  Future<void> saveTaskProgress(TaskProgressModel progress) async {
    await _progressBox?.put(dateKey(progress.date), progress.toMap());
  }

  int computeStreak() {
    final completed = completedDateKeys();

    int streak = 0;
    var cursor = DateTime.now().dateOnly();

    while (true) {
      final key = dateKey(cursor);
      if (!completed.contains(key)) {
        break;
      }
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return streak;
  }

  FeedbackModel? loadFeedback(DateTime date) {
    final raw = _feedbackBox?.get(dateKey(date));
    if (raw is Map) {
      return FeedbackModel.fromMap(raw);
    }
    return null;
  }

  Future<void> saveFeedback(FeedbackModel feedback) async {
    await _feedbackBox?.put(dateKey(feedback.createdAt), feedback.toMap());
  }

  Future<void> clearAll() async {
    await Future.wait([
      _userBox?.clear() ?? Future.value(),
      _planBox?.clear() ?? Future.value(),
      _progressBox?.clear() ?? Future.value(),
      _feedbackBox?.clear() ?? Future.value(),
    ]);
  }

  static String dateKey(DateTime date) {
    final local = date.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }
}

extension on DateTime {
  DateTime dateOnly() => DateTime(year, month, day);
}
