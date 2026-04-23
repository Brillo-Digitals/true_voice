import 'dart:async';

import 'package:flutter/services.dart';
import 'package:true_voice/services/tts_service.dart';

class CelebrationService {
  CelebrationService._();

  static final CelebrationService instance = CelebrationService._();

  DateTime? _lastPlayedAt;

  Future<void> playCue({required String phrase}) async {
    final now = DateTime.now();
    final previous = _lastPlayedAt;
    if (previous != null && now.difference(previous).inMilliseconds < 1200) {
      return;
    }
    _lastPlayedAt = now;

    unawaited(HapticFeedback.mediumImpact());
    unawaited(SystemSound.play(SystemSoundType.alert));
    unawaited(TtsService.instance.speak(phrase));
  }
}
