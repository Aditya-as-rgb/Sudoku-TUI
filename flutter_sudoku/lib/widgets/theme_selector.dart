import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sudoku_flutter/theme/app_theme.dart';
import 'package:sudoku_flutter/theme/theme_manager.dart';

class ThemeSelector extends ConsumerWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.sudokuColors;
    return IconButton(
      icon: const Icon(Icons.brightness_6),
      onPressed: () {
        // Show theme selection dialog
        _showThemeDialog(context, ref);
      },
      tooltip: 'Change Theme',
      color: colors.btnFg,
    );
  }

  void _showThemeDialog(BuildContext context, WidgetRef ref) {
    final colors = context.sudokuColors;
    final selected = ref.read(themeProvider);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: colors.boardBg,
          title: Text(
            'Select Theme',
            style: TextStyle(
              color: colors.titleFg,
            ),
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: [
                _buildThemeOption(
                  context,
                  ref,
                  'Tokyo Night',
                  AppThemeType.tokyoNight,
                  colors,
                  selected,
                ),
                _buildThemeOption(
                  context,
                  ref,
                  'Gruvbox Dark',
                  AppThemeType.gruvboxDark,
                  colors,
                  selected,
                ),
                // Add more themes as they are implemented
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildThemeOption(
      BuildContext context,
      WidgetRef ref,
      String name,
      AppThemeType themeType,
      SudokuColors currentColors,
      AppThemeType currentTheme) {
    final bool isSelected = currentTheme == themeType;
    final themeData = _getThemeData(themeType);

    return ListTile(
      leading: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: isSelected ? themeData.accent : themeData.cellBg,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      title: Text(
        name,
        style: TextStyle(
          color: themeData.givenText,
        ),
      ),
      trailing:
          isSelected ? Icon(Icons.check, color: currentColors.flashOk) : null,
      onTap: () {
        ref.read(themeProvider.notifier).setTheme(themeType);
        Navigator.of(context).pop();
      },
    );
  }

  SudokuColors _getThemeData(AppThemeType type) {
    switch (type) {
      case AppThemeType.tokyoNight:
        return SudokuColors.tokyoNight;
      case AppThemeType.gruvboxDark:
        return SudokuColors.gruvboxDark;
    }
  }
}
