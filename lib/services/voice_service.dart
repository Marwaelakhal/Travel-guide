// BACKEND – voice for the phrase coach: the phone says the Arabic word
// (text-to-speech) and listens to the tourist (speech recognition).
// Works on iPhone, Android and Chrome. Nothing is recorded or saved.
import "dart:async";

import "package:flutter_tts/flutter_tts.dart";
import "package:speech_to_text/speech_to_text.dart";

abstract class VoiceService {
  /// Says [arabic] out loud, slowly. Returns false when this device has
  /// no Arabic voice, so the screen can explain why nothing was heard.
  Future<bool> speak(String arabic);

  /// Listens once and returns what the person said (Arabic text),
  /// or null when the microphone is not allowed / not available.
  Future<String?> listen();
}

class DeviceVoiceService implements VoiceService {
  final _tts = FlutterTts();
  final _stt = SpeechToText();
  bool? _sttReady;

  @override
  Future<bool> speak(String arabic) async {
    try {
      final lang = await _arabicLanguage();
      if (lang == null) return false;
      await _tts.setLanguage(lang);
      await _tts.setSpeechRate(0.4);
      await _tts.awaitSpeakCompletion(true);
      await _tts.speak(arabic);
      return true;
    } catch (_) {
      return false; // No voice engine on this device.
    }
  }

  /// Picks an Arabic voice: Egyptian first, then any other Arabic one
  /// (ar-SA, ar-AE ...). Returns null when the device has none.
  Future<String?> _arabicLanguage() async {
    // Browsers load their voice list a moment after the page opens.
    for (var i = 0; i < 5; i++) {
      final raw = await _tts.getVoices;
      final locales = <String>[
        if (raw is List)
          for (final v in raw)
            if (v is Map) "${v["locale"]}".replaceAll("_", "-"),
      ];
      final arabic = locales
          .where((l) => l.toLowerCase().startsWith("ar"))
          .toList();
      if (arabic.isNotEmpty) {
        return arabic.firstWhere(
          (l) => l.toLowerCase() == "ar-eg",
          orElse: () => arabic.first,
        );
      }
      if (locales.isNotEmpty) return null; // voices loaded, none Arabic
      await Future.delayed(const Duration(milliseconds: 300));
    }
    return "ar-EG"; // the device gave no list – just try Egyptian Arabic
  }

  @override
  Future<String?> listen() async {
    try {
      _sttReady ??= await _stt.initialize();
      if (_sttReady != true) return null;
      final done = Completer<String?>();
      var heard = "";
      await _stt.listen(
        listenOptions: SpeechListenOptions(
          localeId: "ar_EG",
          listenFor: const Duration(seconds: 6),
          pauseFor: const Duration(seconds: 2),
        ),
        onResult: (r) {
          heard = r.recognizedWords;
          if (r.finalResult && !done.isCompleted) done.complete(heard);
        },
      );
      // Safety net if the engine never sends a final result.
      Future.delayed(const Duration(seconds: 8), () {
        if (!done.isCompleted) {
          _stt.stop();
          done.complete(heard);
        }
      });
      return await done.future;
    } catch (_) {
      return null;
    }
  }
}

/// The one voice service the app uses (tests swap it for a fake).
VoiceService voice = DeviceVoiceService();
