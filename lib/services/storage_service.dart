import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/models/custom_voice.dart';
import '../core/models/history_item.dart';

class StorageService {
  final SharedPreferences _prefs;
  static const _voicesKey = 'custom_voices';
  static const _themeKey = 'app_theme_mode';
  static const _colorKey = 'app_primary_color';
  static const _historyKey = 'conversion_history';

  StorageService(this._prefs);

  ThemeMode getThemeMode() {
    final String? data = _prefs.getString(_themeKey);
    if (data == 'ThemeMode.light') return ThemeMode.light;
    if (data == 'ThemeMode.dark') return ThemeMode.dark;
    return ThemeMode.system;
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeKey, mode.toString());
  }

  Color getPrimaryColor() {
    final int? colorValue = _prefs.getInt(_colorKey);
    if (colorValue != null) return Color(colorValue);
    return Colors.deepPurpleAccent; // Default color
  }

  Future<void> savePrimaryColor(Color color) async {
    await _prefs.setInt(_colorKey, color.toARGB32());
  }

  List<CustomVoice> getCustomVoices() {
    final String? data = _prefs.getString(_voicesKey);
    if (data == null) return [];
    
    final List<dynamic> jsonList = jsonDecode(data);
    return jsonList.map((json) => CustomVoice.fromJson(json)).toList();
  }

  Future<void> saveCustomVoice(CustomVoice voice) async {
    final voices = getCustomVoices();
    final index = voices.indexWhere((v) => v.id == voice.id);
    if (index >= 0) {
      voices[index] = voice;
    } else {
      voices.add(voice);
    }
    
    await _prefs.setString(
      _voicesKey,
      jsonEncode(voices.map((v) => v.toJson()).toList()),
    );
  }

  Future<void> deleteCustomVoice(String id) async {
    final voices = getCustomVoices();
    voices.removeWhere((v) => v.id == id);
    
    await _prefs.setString(
      _voicesKey,
      jsonEncode(voices.map((v) => v.toJson()).toList()),
    );
  }

  List<HistoryItem> getHistory() {
    final String? data = _prefs.getString(_historyKey);
    if (data == null) return [];
    
    final List<dynamic> jsonList = jsonDecode(data);
    return jsonList.map((json) => HistoryItem.fromJson(json)).toList();
  }

  Future<void> saveHistoryItem(HistoryItem item) async {
    final history = getHistory();
    history.insert(0, item); // Add to beginning
    
    await _prefs.setString(
      _historyKey,
      jsonEncode(history.map((h) => h.toJson()).toList()),
    );
  }

  Future<void> deleteHistoryItem(String id) async {
    final history = getHistory();
    history.removeWhere((h) => h.id == id);
    
    await _prefs.setString(
      _historyKey,
      jsonEncode(history.map((h) => h.toJson()).toList()),
    );
  }
}
