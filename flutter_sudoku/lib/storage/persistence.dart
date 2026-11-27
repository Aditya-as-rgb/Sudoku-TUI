import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:sudoku_flutter/game/game_state.dart';

class PersistenceService {
  static const String _settingsBox = 'settingsBox';
  static const String _statsBox = 'statsBox';
  static const String _ongoingGameBox = 'ongoingGameBox';
  static const String _themesBox = 'themesBox';

  // Settings
  Future<void> saveSettings(Map<String, dynamic> settings) async {
    final box = await Hive.openBox(_settingsBox);
    await box.put('settings', settings);
  }

  Future<Map<String, dynamic>> loadSettings() async {
    final box = await Hive.openBox(_settingsBox);
    return Map<String, dynamic>.from(box.get('settings', defaultValue: {
      'sound': true,
      'haptic': true,
      'auto_check': true,
      'theme': 'tokyoNight',
    }) as Map);
  }

  // Stats
  Future<void> saveStats(Map<String, dynamic> stats) async {
    final box = await Hive.openBox(_statsBox);
    await box.put('stats', stats);
  }

  Future<Map<String, dynamic>> loadStats() async {
    final box = await Hive.openBox(_statsBox);
    return Map<String, dynamic>.from(box.get('stats', defaultValue: {
      'best_easy': 0,
      'best_medium': 0,
      'best_hard': 0,
      'best_expert': 0,
      'streak': 0,
      'last_date': '',
      'total': 0,
    }) as Map);
  }

  // Ongoing game
  Future<void> saveOngoingGame(GameState gameState) async {
    final box = await Hive.openBox(_ongoingGameBox);
    await box.put('gameState', jsonEncode(gameState));
  }

  Future<GameState?> loadOngoingGame() async {
    final box = await Hive.openBox(_ongoingGameBox);
    final data = box.get('gameState');
    if (data == null) return null;
    if (data is String) {
      return GameState.fromJson(jsonDecode(data) as Map<String, dynamic>);
    }

    // Older versions stored a Hive map and did not save the starting board.
    // The earliest undo entry contains the original clues when it is present.
    if (data is Map) {
      Map original = data;
      var history = original['undoStack'];
      while (history is List && history.isNotEmpty && history.first is Map) {
        original = history.first as Map;
        history = original['undoStack'];
      }
      final migrated = Map<String, dynamic>.from(data);
      migrated['puzzle'] = original['board'];
      migrated['pencils'] = Map<String, dynamic>.from(data['pencils'] as Map);
      migrated['undoStack'] = [];
      migrated['redoStack'] = [];
      return GameState.fromJson(migrated);
    }
    return null;
  }

  Future<void> clearOngoingGame() async {
    final box = await Hive.openBox(_ongoingGameBox);
    await box.clear();
  }

  // Custom Themes (for future implementation)
  Future<void> saveCustomTheme(
      String name, Map<String, dynamic> themeData) async {
    final box = await Hive.openBox(_themesBox);
    await box.put(name, themeData);
  }

  Future<Map<String, dynamic>?> loadCustomTheme(String name) async {
    final box = await Hive.openBox(_themesBox);
    return box.get(name) as Map<String, dynamic>?;
  }

  Future<List<String>> getCustomThemeNames() async {
    final box = await Hive.openBox(_themesBox);
    return box.keys.cast<String>().toList();
  }
}
