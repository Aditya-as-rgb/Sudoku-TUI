import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sudoku_flutter/theme/app_theme.dart';
import 'package:sudoku_flutter/storage/persistence.dart';
import 'package:sudoku_flutter/game/game_state.dart';
import 'package:sudoku_flutter/screens/menu_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final PersistenceService _persistence = PersistenceService();
  bool _soundEnabled = true;
  bool _hapticEnabled = true;
  bool _autoCheckEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _persistence.loadSettings();
    if (!mounted) return;
    setState(() {
      _soundEnabled = settings['sound'] ?? true;
      _hapticEnabled = settings['haptic'] ?? true;
      _autoCheckEnabled = settings['auto_check'] ?? true;
    });
  }

  Future<void> _saveSettings() async {
    await ref.read(gameStateProvider.notifier).updateSettings({
      'sound': _soundEnabled,
      'haptic': _hapticEnabled,
      'auto_check': _autoCheckEnabled,
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.sudokuColors;
    return Scaffold(
      backgroundColor: colors.boardBg,
      appBar: AppBar(
        title: Text('Settings', style: TextStyle(color: colors.btnFg)),
        backgroundColor: colors.btnBg,
        foregroundColor: colors.btnFg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ListView(
          children: [
            _buildSwitchTile(
              'Sound effects',
              'Toggle game sound effects',
              _soundEnabled,
              (value) => setState(() {
                _soundEnabled = value;
                _saveSettings();
              }),
              colors,
            ),
            const SizedBox(height: 16),
            _buildSwitchTile(
              'Haptic feedback',
              'Toggle device vibration feedback',
              _hapticEnabled,
              (value) => setState(() {
                _hapticEnabled = value;
                _saveSettings();
              }),
              colors,
            ),
            const SizedBox(height: 16),
            _buildSwitchTile(
              'Auto-check mistakes',
              'Highlight incorrect entries and count mistakes as you play',
              _autoCheckEnabled,
              (value) => setState(() {
                _autoCheckEnabled = value;
                _saveSettings();
              }),
              colors,
            ),
            const SizedBox(height: 24),
            _buildResetButton(colors),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value,
      ValueChanged<bool> onChanged, SudokuColors colors) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          color: colors.givenText,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: colors.accent,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: colors.accent,
      ),
    );
  }

  Widget _buildResetButton(SudokuColors colors) {
    return ElevatedButton(
      onPressed: _confirmReset,
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.delBg,
        foregroundColor: colors.delFg,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: const Text('Reset Best Times & Stats'),
    );
  }

  Future<void> _confirmReset() async {
    final colors = context.sudokuColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: colors.boardBg,
          title: Text('Reset Stats?', style: TextStyle(color: colors.titleFg)),
          content: Text(
            'This will permanently delete all best times, streak, and total solved count.',
            style: TextStyle(color: colors.givenText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancel', style: TextStyle(color: colors.accent)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.errorText,
                foregroundColor: colors.delFg,
              ),
              child: const Text('RESET'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      await _persistence.saveStats({
        'best_easy': 0,
        'best_medium': 0,
        'best_hard': 0,
        'best_expert': 0,
        'streak': 0,
        'last_date': '',
        'total': 0,
      });
      if (mounted) ref.invalidate(statsProvider);
    }
  }
}
