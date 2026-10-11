import 'dart:developer';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class SpeechService {
  static final SpeechService _instance = SpeechService._internal();
  factory SpeechService() => _instance;
  SpeechService._internal();

  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isAvailable = false;

  Future<bool> initialize() async {
    try {
      _isAvailable = await _speech.initialize(
        onError: (val) => log('Speech error: $val'),
        onStatus: (val) => log('Speech status: $val'),
      );
    } catch (e) {
      log('Speech init error: $e');
      _isAvailable = false;
    }
    return _isAvailable;
  }

  bool get isListening => _speech.isListening;

  Future<void> startListening({
    required Function(String recognizedWords) onResult,
  }) async {
    if (!_isAvailable) {
      final available = await initialize();
      if (!available) return;
    }

    await _speech.listen(
      onResult: (result) {
        onResult(result.recognizedWords);
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 5),
      partialResults: true,
      localeId: "en_US",
      cancelOnError: true,
      listenMode: stt.ListenMode.dictation,
    );
  }

  Future<void> stopListening() async {
    if (_speech.isListening) {
      await _speech.stop();
    }
  }
}
