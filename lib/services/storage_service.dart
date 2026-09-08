import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/models/custom_voice.dart';
import '../core/models/history_item.dart';
import 'database_service.dart';

class StorageService {
  final SharedPreferences _prefs;
  final DatabaseService _dbService;
  
  static const _voicesKey = 'custom_voices';
  static const _themeKey = 'app_theme_mode';
  static const _colorKey = 'app_primary_color';
  static const _onboardingKey = 'has_completed_onboarding';

  StorageService(this._prefs, this._dbService);

  bool hasCompletedOnboarding() {
    return _prefs.getBool(_onboardingKey) ?? false;
  }

  Future<void> setOnboardingCompleted() async {
    await _prefs.setBool(_onboardingKey, true);
  }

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

  // History Operations (using SQLite)
  Future<List<HistoryItem>> getHistory() async {
    return await _dbService.getHistory();
  }

  Future<void> saveHistoryItem(HistoryItem item) async {
    await _dbService.insertHistoryItem(item);
  }

  Future<void> deleteHistoryItem(String id) async {
    await _dbService.deleteHistoryItem(id);
  }
}
