import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sudoku_flutter/theme/app_theme.dart';

enum AppThemeType {
  tokyoNight,
  gruvboxDark,
}

class ThemeNotifier extends StateNotifier<AppThemeType> {
  ThemeNotifier() : super(AppThemeType.tokyoNight) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeName = prefs.getString('theme');
    if (!mounted) return;
    state = AppThemeType.values.firstWhere(
      (theme) => theme.name == themeName,
      orElse: () => AppThemeType.tokyoNight,
    );
  }

  Future<void> setTheme(AppThemeType theme) async {
    state = theme;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', theme.name);
  }

  SudokuColors get currentColors {
    switch (state) {
      case AppThemeType.tokyoNight:
        return SudokuColors.tokyoNight;
      case AppThemeType.gruvboxDark:
        return SudokuColors.gruvboxDark;
    }
  }

  ThemeData get lightThemeData => _buildThemeData(Brightness.light);
  ThemeData get darkThemeData => _buildThemeData(Brightness.dark);

  ThemeData _buildThemeData(Brightness brightness) {
    final colors = currentColors;
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.accent,
        brightness: brightness,
        surface: colors.cellBg,
        onSurface: colors.givenText,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: colors.boardBg,
      primaryColor: colors.accent,
      extensions: [colors],
      // Override button themes to use our colors
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.btnBg,
          foregroundColor: colors.btnFg,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      // Input decoration theme for consistency
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.cellBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.gridLine),
        ),
      ),
    );
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, AppThemeType>((ref) {
  return ThemeNotifier();
});

final currentColorsProvider = Provider<SudokuColors>((ref) {
  ref.watch(themeProvider);
  return ref.read(themeProvider.notifier).currentColors;
});

final lightThemeProvider = Provider<ThemeData>((ref) {
  ref.watch(themeProvider);
  return ref.read(themeProvider.notifier).lightThemeData;
});

final darkThemeProvider = Provider<ThemeData>((ref) {
  ref.watch(themeProvider);
  return ref.read(themeProvider.notifier).darkThemeData;
});

// Provider for theme mode (light/dark/system)
final themeModeProvider = StateProvider<ThemeMode>((ref) {
  return ThemeMode.dark; // Default to dark for Sudoku
});
