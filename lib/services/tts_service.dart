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
    final dynamic voices = await _flutterTts.getVoices;
    if (voices == null) return [];

    List<Map<String, String>> availableVoices = [];
    for (var voice in voices) {
      if (voice is Map) {
        availableVoices.add({
          "name": voice["name"]?.toString() ?? "",
          "locale": voice["locale"]?.toString() ?? "",
        });
      }
    }
    return availableVoices;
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
