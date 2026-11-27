import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sudoku_flutter/theme/theme_manager.dart';
import 'package:sudoku_flutter/screens/menu_screen.dart';
import 'package:sudoku_flutter/screens/game_screen.dart';
import 'package:sudoku_flutter/screens/settings_screen.dart';

class SudokuApp extends ConsumerWidget {
  const SudokuApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final lightTheme = ref.watch(lightThemeProvider);
    final darkTheme = ref.watch(darkThemeProvider);

    return MaterialApp(
      title: 'Sudoku',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      home: const MenuScreen(),
      routes: {
        '/game': (context) => const GameScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}