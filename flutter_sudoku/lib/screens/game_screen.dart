import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sudoku_flutter/game/game_state.dart';
import 'package:sudoku_flutter/game/guided_hint.dart';
import 'package:sudoku_flutter/theme/app_theme.dart';
import 'package:sudoku_flutter/widgets/footer_buttons.dart';
import 'package:sudoku_flutter/widgets/number_pad.dart';
import 'package:sudoku_flutter/widgets/sudoku_grid.dart';
import 'package:sudoku_flutter/widgets/theme_selector.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with WidgetsBindingObserver {
  late final GameStateNotifier _game;
  bool _showingExit = false;
  bool _manuallyPaused = false;
  GuidedHint? _hint;
  final _hintKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _game = ref.read(gameStateProvider.notifier);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _game.stopTimer();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!_manuallyPaused) _game.resumeGame();
    } else {
      unawaited(_game.pauseGame());
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.sudokuColors;
    final game = ref.watch(gameStateProvider);
    ref.listen(gameStateProvider, (previous, next) {
      if (_hint != null &&
          (previous?.board != next.board ||
              previous?.selected != next.selected)) {
        setState(() => _hint = null);
      }
      if (previous?.isFinished == false && next.isFinished) {
        unawaited(_showResult(next));
      }
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmExit());
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sudoku'),
          backgroundColor: colors.boardBg,
          foregroundColor: colors.givenText,
          leading: IconButton(
            tooltip: 'Back to menu',
            onPressed: _confirmExit,
            icon: const BackButtonIcon(),
          ),
          actions: [
            const ThemeSelector(),
            IconButton(
              tooltip: 'New puzzle',
              onPressed: _confirmNewPuzzle,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width =
                  math.min(520.0, math.max(0.0, constraints.maxWidth - 24));
              final boardSize = math.min(
                width,
                math.max(
                    220.0,
                    constraints.maxHeight -
                        NumberPad.heightFor(width) -
                        FooterButtons.height -
                        72),
              );
              final status = _buildStatus(game);
              if (game.isPaused) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: SizedBox(width: width, child: status),
                    ),
                    Expanded(
                      child: Center(
                        child: FilledButton.icon(
                          onPressed: _togglePause,
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Resume puzzle'),
                        ),
                      ),
                    ),
                  ],
                );
              }

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Center(
                      child: SizedBox(
                        width: width,
                        child: Column(
                          children: [
                            status,
                            const SizedBox(height: 8),
                            SizedBox.square(
                              dimension: boardSize,
                              child: const SudokuGrid(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: width,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: 8),
                            if (_hint case final hint?) _buildHint(hint),
                            FooterButtons(onHint: _showHint),
                            const SizedBox(height: 4),
                            NumberPad(width: width),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatus(GameState game) {
    final colors = context.sudokuColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            game.difficulty.toUpperCase(),
            style: TextStyle(color: colors.accent, fontWeight: FontWeight.bold),
          ),
        ),
        Flexible(
          flex: 2,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(_formatTime(game.elapsedSeconds))),
              IconButton(
                tooltip: game.isPaused ? 'Resume timer' : 'Pause timer',
                onPressed: game.isFinished ? null : _togglePause,
                icon: Icon(game.isPaused ? Icons.play_arrow : Icons.pause),
                color: colors.btnFg,
              ),
            ],
          ),
        ),
        if (game.autoCheckEnabled)
          Flexible(
            flex: 2,
            child: Text(
              '${game.mistakes}/${game.maxMistakes} mistakes',
              textAlign: TextAlign.end,
              style: TextStyle(color: colors.errorText),
            ),
          ),
      ],
    );
  }

  void _togglePause() {
    if (ref.read(gameStateProvider).isPaused) {
      _manuallyPaused = false;
      _game.resumeGame();
    } else {
      _manuallyPaused = true;
      unawaited(_game.pauseGame());
    }
  }

  void _showHint() {
    final hint = _game.guide();
    if (hint == null) return;
    final (row, col) = hint.cell;
    _game.selectCell(row, col);
    setState(() => _hint = hint);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final hintContext = _hintKey.currentContext;
      if (hintContext != null) {
        unawaited(Scrollable.ensureVisible(
          hintContext,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          duration: const Duration(milliseconds: 180),
        ));
      }
    });
  }

  Widget _buildHint(GuidedHint hint) {
    final colors = context.sudokuColors;
    final (row, col) = hint.cell;
    return Card(
      key: _hintKey,
      color: colors.cellBg,
      margin: const EdgeInsets.only(bottom: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Row ${row + 1}, column ${col + 1}',
              style:
                  TextStyle(color: colors.accent, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(hint.explanation),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  onPressed: () => setState(() => _hint = null),
                  child: const Text('Dismiss'),
                ),
                TextButton(
                  onPressed: () {
                    _game.reveal(cell: hint.cell);
                    if (_hint != null) setState(() => _hint = null);
                  },
                  child: const Text('Reveal'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmExit() async {
    if (_showingExit) return;
    _showingExit = true;
    final exit = await _confirm(
      'Back to menu?',
      'Your puzzle will be saved so you can continue later.',
      'Save and exit',
    );
    _showingExit = false;
    if (!exit || !mounted) return;
    await _game.pauseGame();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _confirmNewPuzzle() async {
    final start = await _confirm(
      'Start a new puzzle?',
      'This will replace your current puzzle.',
      'New puzzle',
    );
    if (start && mounted) {
      _manuallyPaused = false;
      _game.restart();
    }
  }

  Future<bool> _confirm(String title, String message, String action) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel')),
              FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(action)),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _showResult(GameState game) async {
    final playAgain = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          icon: Icon(
              game.won ? Icons.emoji_events_outlined : Icons.flag_outlined),
          title: Text(game.won ? 'Puzzle solved' : 'Game over'),
          content: Text(game.won
              ? 'Time ${_formatTime(game.elapsedSeconds)} · ${game.hintsUsed} reveals used'
              : 'You reached the ${game.maxMistakes}-mistake limit.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Menu')),
            FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('New puzzle')),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (playAgain == true) {
      _manuallyPaused = false;
      _game.restart();
    } else {
      Navigator.of(context).pop();
    }
  }

  String _formatTime(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
}
