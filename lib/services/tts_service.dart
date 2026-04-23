import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  TtsService._();

  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _configured = false;

  Future<void> _ensureConfigured() async {
    if (_configured) {
      return;
    }
    await _tts.awaitSpeakCompletion(true);
    final langs = await _tts.getLanguages;
    final normalized = <String>{
      if (langs is List) ...langs.map((e) => e.toString().toLowerCase()),
    };

    final candidates = <String>['en-US', 'en-GB', 'en_AU', 'en_US'];

    String? selected;
    for (final candidate in candidates) {
      if (normalized.contains(candidate.toLowerCase())) {
        selected = candidate;
        break;
      }
    }

    selected ??= langs is List && langs.isNotEmpty
        ? langs.first.toString()
        : 'en-US';

    try {
      await _tts.setLanguage(selected);
    } catch (_) {
      // Ignore and let engine pick default language.
    }
    await _tts.setSpeechRate(0.45);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _configured = true;
  }

  Future<bool> speak(String text) async {
    final message = text.trim();
    if (message.isEmpty) {
      return false;
    }
    try {
      await _ensureConfigured();
      await _tts.stop();
      final result = await _tts.speak(message);
      return result == null || result == 1;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
