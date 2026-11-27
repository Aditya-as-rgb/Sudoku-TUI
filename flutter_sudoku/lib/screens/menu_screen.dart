import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sudoku_flutter/game/game_state.dart';
import 'package:sudoku_flutter/storage/persistence.dart';
import 'package:sudoku_flutter/theme/app_theme.dart';
import 'package:sudoku_flutter/widgets/theme_selector.dart';

const _difficulties = ['Easy', 'Medium', 'Hard', 'Expert'];

final statsProvider = FutureProvider<Map<String, dynamic>>(
  (ref) => PersistenceService().loadStats(),
);

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.sudokuColors;
    final ready = ref.watch(gameReadyProvider);
    final stats = ref.watch(statsProvider).valueOrNull ?? {};
    final hasGame = ref.watch(
        gameStateProvider.select((game) => game.hasPuzzle && !game.isFinished));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.boardBg,
        foregroundColor: colors.givenText,
        actions: [
          const ThemeSelector(),
          IconButton(
            tooltip: 'Settings',
            onPressed: ready.hasValue
                ? () => Navigator.of(context).pushNamed('/settings')
                : null,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Sudoku',
                      style:
                          Theme.of(context).textTheme.displayMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colors.titleFg,
                              )),
                  const SizedBox(height: 8),
                  Text(
                    '${stats['total'] ?? 0} solved  ·  ${stats['streak'] ?? 0} day streak',
                    style: TextStyle(color: colors.givenText),
                  ),
                  const SizedBox(height: 28),
                  if (ready.isLoading) const LinearProgressIndicator(),
                  if (ready.hasError)
                    const Text('Could not load your saved game.'),
                  if (hasGame) ...[
                    FilledButton.icon(
                      onPressed: () => _openGame(context, ref),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Continue puzzle'),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text('New puzzle',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final difficulty in _difficulties)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: FilledButton(
                        onPressed: ready.hasValue
                            ? () =>
                                _openGame(context, ref, difficulty: difficulty)
                            : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.btnBg,
                          foregroundColor: colors.btnFg,
                          minimumSize: const Size(0, 48),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Row(
                          children: [
                            Expanded(child: Text(difficulty)),
                            Text(_bestTime(
                                stats['best_${difficulty.toLowerCase()}']
                                        as int? ??
                                    0)),
                            const SizedBox(width: 8),
                            const Icon(Icons.chevron_right, size: 18),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openGame(BuildContext context, WidgetRef ref,
      {String? difficulty}) async {
    final controller = ref.read(gameStateProvider.notifier);
    final game = ref.read(gameStateProvider);
    if (difficulty != null && game.hasPuzzle && !game.isFinished) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Replace current puzzle?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('New puzzle')),
          ],
        ),
      );
      if (replace != true || !context.mounted) return;
    }

    if (difficulty == null) {
      controller.resumeGame();
    } else {
      controller.startNewGame(difficulty.toLowerCase());
    }
    await Navigator.of(context).pushNamed('/game');
    if (!context.mounted) return;
    await controller.statsSaved;
    if (context.mounted) ref.invalidate(statsProvider);
  }

  String _bestTime(int seconds) {
    if (seconds == 0) return '—';
    final minutes = seconds ~/ 60;
    final remaining = (seconds % 60).toString().padLeft(2, '0');
    return 'Best $minutes:$remaining';
  }
}
