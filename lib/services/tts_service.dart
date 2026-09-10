import 'dart:io';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:path_provider/path_provider.dart';

class TtsService {
  final FlutterTts _flutterTts = FlutterTts();

  TtsService() {
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.awaitSpeakCompletion(true);
    if (Platform.isIOS) {
      await _flutterTts.setSharedInstance(true);
      await _flutterTts.setIosAudioCategory(
        IosTextToSpeechAudioCategory.playback,
        [
          IosTextToSpeechAudioCategoryOptions.allowBluetooth,
          IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
          IosTextToSpeechAudioCategoryOptions.mixWithOthers,
        ],
        IosTextToSpeechAudioMode.defaultMode,
      );
    }
  }

  Future<List<Map<String, String>>> getVoices() async {
    for (int attempt = 0; attempt < 4; attempt++) {
      try {
        final dynamic voices = await _flutterTts.getVoices;
        if (voices is List && voices.isNotEmpty) {
          List<Map<String, String>> availableVoices = [];
          for (var voice in voices) {
            if (voice is Map) {
              final name = voice["name"]?.toString() ?? "";
              if (name.isNotEmpty) {
                availableVoices.add({
                  "name": name,
                  "locale": voice["locale"]?.toString() ?? "",
                });
              }
            }
          }
          if (availableVoices.isNotEmpty) {
            return availableVoices;
          }
        }
      } catch (_) {}

      if (attempt < 3) {
        await Future.delayed(Duration(milliseconds: 250 * (attempt + 1)));
      }
    }
    return [];
  }

  Future<List<String>> getLanguages() async {
    try {
      final dynamic langs = await _flutterTts.getLanguages;
      if (langs is List) {
        return langs
            .map((l) => l.toString())
            .where((l) => l.trim().isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> setLanguage(String language) async {
    try {
      await _flutterTts.setLanguage(language);
    } catch (_) {}
  }

  Future<void> setVoice(Map<String, String> voice) async {
    await _flutterTts.setVoice(voice);
  }

  Future<void> setPitch(double pitch) async {
    await _flutterTts.setPitch(pitch);
  }

  Future<void> setRate(double rate) async {
    await _flutterTts.setSpeechRate(rate);
  }

  Future<void> speak(String text) async {
    await _flutterTts.speak(text);
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }

  Future<String?> synthesizeToFile(String text, String fileNamePrefix) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      String fileName = Platform.isAndroid
          ? "${fileNamePrefix}_output.wav"
          : "${fileNamePrefix}_output.caf";
      String filePath = "${directory.path}/$fileName";

      final result = await _flutterTts.synthesizeToFile(
        text,
        Platform.isAndroid ? fileName : filePath,
      );

      if (result == 1) {
        return filePath;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
