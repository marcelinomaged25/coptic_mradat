import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const _kFavourites = 'mardat_favourites';
  static const _kPositions = 'mardat_positions_sec';
  static const _kLastItemId = 'mardat_last_item_id';
  static const _kLastSectionId = 'mardat_last_section_id';
  static const _kThemeMode = 'mardat_theme_mode';
  static const _kTextSizeStep = 'mardat_text_size_step';
  static const _kDefaultSpeed = 'mardat_default_speed';

  Set<String> loadFavourites() {
    return (_prefs.getStringList(_kFavourites) ?? const <String>[]).toSet();
  }

  Future<void> saveFavourites(Set<String> ids) async {
    await _prefs.setStringList(_kFavourites, ids.toList(growable: false));
  }

  Map<String, int> loadPositions() {
    final raw = _prefs.getString(_kPositions);
    if (raw == null || raw.isEmpty) return {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return map.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  Future<void> savePositions(Map<String, int> positions) async {
    await _prefs.setString(_kPositions, jsonEncode(positions));
  }

  String? loadLastItemId() => _prefs.getString(_kLastItemId);
  String? loadLastSectionId() => _prefs.getString(_kLastSectionId);

  Future<void> saveLastPlayed({
    required String itemId,
    String? sectionId,
  }) async {
    await _prefs.setString(_kLastItemId, itemId);
    if (sectionId != null) {
      await _prefs.setString(_kLastSectionId, sectionId);
    } else {
      await _prefs.remove(_kLastSectionId);
    }
  }

  Future<void> clearListeningHistory() async {
    await _prefs.remove(_kPositions);
    await _prefs.remove(_kLastItemId);
    await _prefs.remove(_kLastSectionId);
  }

  ThemeMode loadThemeMode() {
    return switch (_prefs.getString(_kThemeMode)) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(_kThemeMode, value);
  }

  int loadTextSizeStep() {
    final step = _prefs.getInt(_kTextSizeStep) ?? 1;
    return step.clamp(0, 2);
  }

  Future<void> saveTextSizeStep(int step) async {
    await _prefs.setInt(_kTextSizeStep, step.clamp(0, 2));
  }

  double loadDefaultSpeed() {
    final speed = _prefs.getDouble(_kDefaultSpeed) ?? 1.0;
    if (speed == 0.75 || speed == 1.0 || speed == 1.25) return speed;
    return 1.0;
  }

  Future<void> saveDefaultSpeed(double speed) async {
    await _prefs.setDouble(_kDefaultSpeed, speed);
  }

  static const _kLastCopticDate = 'mardat_last_coptic_date';

  String? loadLastCopticDate() => _prefs.getString(_kLastCopticDate);

  Future<void> saveLastCopticDate(String encoded) async {
    await _prefs.setString(_kLastCopticDate, encoded);
  }
}
