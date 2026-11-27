import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sudoku_flutter/storage/persistence.dart';
import 'package:sudoku_flutter/game/sudoku_generator.dart';
import 'package:sudoku_flutter/game/guided_hint.dart';
import 'package:sudoku_flutter/game/sudoku_solver.dart';
import 'package:sudoku_flutter/game/sudoku_validator.dart';
import 'package:sudoku_flutter/utils/audio_haptic.dart';

part 'game_state.freezed.dart';
part 'game_state.g.dart';

@freezed
class GameState with _$GameState {
  const factory GameState({
    required String difficulty,
    required List<List<int>> board,
    @Default(<List<int>>[]) List<List<int>> puzzle,
    required Map<String, List<int>> pencils, // Stored as "row,col": [marks]
    required List<int> selected, // [row, col]
    required bool pencilMode,
    required int mistakes,
    required int maxMistakes,
    required bool won,
    required bool lost,
    required DateTime startTime,
    required int hintsUsed,
    required List<GameState> undoStack,
    required List<GameState> redoStack,
    required bool autoCheckEnabled,
    required int elapsedSeconds,
    required bool isPaused,
    required DateTime? pauseStartTime,
  }) = _GameState;

  // Required for getters to work with freezed
  const GameState._();

  factory GameState.fromJson(Map<String, dynamic> json) =>
      _$GameStateFromJson(json);

  // Empty constructor for initial state
  factory GameState.empty() {
    return GameState(
      difficulty: 'medium',
      board: List.generate(9, (_) => List.filled(9, 0)),
      pencils: {},
      selected: [4, 4],
      pencilMode: false,
      mistakes: 0,
      maxMistakes: 5,
      won: false,
      lost: false,
      startTime: DateTime.now(),
      hintsUsed: 0,
      undoStack: [],
      redoStack: [],
      autoCheckEnabled: true,
      elapsedSeconds: 0,
      isPaused: false,
      pauseStartTime: null,
    );
  }

  // Getters for computed properties
  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;
  Set<int> get placedNumbers {
    final Set<int> placed = {};
    for (var row in board) {
      for (int val in row) {
        if (val != 0) placed.add(val);
      }
    }
    return placed;
  }

  bool get hasPuzzle => puzzle.isNotEmpty;
  bool get isFinished => won || lost;

  bool isGiven(int row, int col) => hasPuzzle && puzzle[row][col] != 0;

  Set<(int, int)> get conflicts => autoCheckEnabled
      ? SudokuValidator()
          .findConflicts(board)
          .map((cell) => (cell[0], cell[1]))
          .toSet()
      : {};

  bool get isValidMove => SudokuValidator().isValidBoard(board);
}

final gameStateProvider = StateNotifierProvider<GameStateNotifier, GameState>(
  (ref) => GameStateNotifier(),
);

final gameReadyProvider = FutureProvider<void>(
  (ref) => ref.watch(gameStateProvider.notifier).ready,
);

class GameStateNotifier extends StateNotifier<GameState> {
  final PersistenceService _persistence;
  final SudokuGenerator _generator = SudokuGenerator();
  final AudioService _audio = AudioService();
  final HapticService _haptic = HapticService();
  late final Future<void> ready = _restore();
  Map<String, dynamic> _settings = {};
  List<List<int>>? _solution;
  Timer? _timer;
  Future<void> _writes = Future.value();
  Future<void> statsSaved = Future.value();

  GameStateNotifier({PersistenceService? persistence})
      : _persistence = persistence ?? PersistenceService(),
        super(GameState.empty());

  bool get _canPlay => state.hasPuzzle && !state.isPaused && !state.isFinished;

  Future<void> _restore() async {
    final settings = await _persistence.loadSettings();
    final saved = await _persistence.loadOngoingGame();
    if (!mounted) return;
    _settings = settings;
    if (saved == null || saved.isFinished) return;

    final puzzle = saved.hasPuzzle ? saved.puzzle : saved.board;
    if (!puzzle.any((row) => row.any((value) => value != 0))) return;
    _solution = SudokuSolver().solveSudoku(puzzle);
    if (_solution == null) return;
    state = saved.copyWith(
      puzzle: puzzle,
      isPaused: true,
      autoCheckEnabled: _settings['auto_check'] as bool? ?? true,
    );
  }

  Future<void> updateSettings(Map<String, dynamic> settings) async {
    await ready;
    if (!mounted) return;
    _settings = {..._settings, ...settings};
    state = state.copyWith(
        autoCheckEnabled: _settings['auto_check'] as bool? ?? true);
    await _persistence.saveSettings(_settings);
  }

  void _feedback(
      Future<void> Function() sound, Future<void> Function() haptic) {
    if (_settings['sound'] != false) unawaited(sound());
    if (_settings['haptic'] != false) unawaited(haptic());
  }

  Future<void> saveGame() {
    final snapshot = state;
    _writes = _writes.then((_) async {
      if (!snapshot.hasPuzzle || snapshot.isFinished) {
        await _persistence.clearOngoingGame();
      } else {
        await _persistence.saveOngoingGame(snapshot);
      }
    }).catchError((Object error, StackTrace stack) {
      FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stack));
    });
    return _writes;
  }

  void startNewGame(String difficulty) {
    final solution = _generator.generateSolution();
    final puzzle = _generator.makePuzzle(solution, difficulty);
    _solution = solution;
    final firstRow = puzzle.indexWhere((row) => row.contains(0));
    stopTimer();
    state = GameState.empty().copyWith(
      difficulty: difficulty,
      puzzle: puzzle,
      board: puzzle,
      selected: [firstRow, puzzle[firstRow].indexOf(0)],
      autoCheckEnabled: _settings['auto_check'] as bool? ?? true,
    );
    unawaited(saveGame());
    resumeGame();
  }

  void restart() => startNewGame(state.difficulty);

  void selectCell(int row, int col) {
    if (_canPlay) state = state.copyWith(selected: [row, col]);
  }

  bool canEdit(int row, int col) => _canPlay && !state.isGiven(row, col);

  bool isWrong(int row, int col, int number) {
    final solution = _solution;
    return solution != null && solution[row][col] != number;
  }

  GameState _snapshot() =>
      state.copyWith(undoStack: [], redoStack: [], puzzle: []);

  List<GameState> _push(List<GameState> history) => [
        ...history.skip(history.length >= 100 ? 1 : 0),
        _snapshot(),
      ];

  void _commit(GameState next) {
    state = next.copyWith(undoStack: _push(state.undoStack), redoStack: []);
    unawaited(saveGame());
    if (state.isFinished) stopTimer();
    if (state.won) {
      _feedback(_audio.playWinSound, _haptic.winFeedback);
      final completed = state;
      statsSaved = statsSaved
          .then((_) => _updateStatsOnWin(completed))
          .catchError((Object error, StackTrace stack) {
        FlutterError.reportError(
            FlutterErrorDetails(exception: error, stack: stack));
      });
    }
  }

  void input(int row, int col, int number) {
    if (!canEdit(row, col) || number < 1 || number > 9) return;
    final key = '$row,$col';
    if (state.pencilMode) {
      if (state.board[row][col] != 0) return;
      final pencils = Map<String, List<int>>.of(state.pencils);
      final marks = List<int>.of(pencils[key] ?? []);
      if (!marks.remove(number)) marks.add(number);
      if (marks.isEmpty) {
        pencils.remove(key);
      } else {
        pencils[key] = marks;
      }
      _commit(state.copyWith(pencils: pencils));
      _feedback(_audio.playPencilSound, _haptic.lightImpact);
    } else if (state.board[row][col] != number) {
      _place(row, col, number);
    }
  }

  void _place(int row, int col, int number, {bool hint = false}) {
    final board = _copyBoard();
    board[row][col] = number;
    final pencils = Map<String, List<int>>.of(state.pencils)
      ..remove('$row,$col');
    final wrong = isWrong(row, col, number);
    if (!wrong || !state.autoCheckEnabled) {
      for (final key in pencils.keys.toList()) {
        final [r, c] = key.split(',').map(int.parse).toList();
        if (r == row ||
            c == col ||
            (r ~/ 3 == row ~/ 3 && c ~/ 3 == col ~/ 3)) {
          final marks = pencils[key]!.where((mark) => mark != number).toList();
          if (marks.isEmpty) {
            pencils.remove(key);
          } else {
            pencils[key] = marks;
          }
        }
      }
    }

    final won = SudokuValidator().isValidBoard(board);
    final mistake = wrong && state.autoCheckEnabled && !won;
    final mistakes = state.mistakes + (mistake ? 1 : 0);
    _commit(state.copyWith(
      board: board,
      pencils: pencils,
      selected: [row, col],
      hintsUsed: state.hintsUsed + (hint ? 1 : 0),
      mistakes: mistakes,
      won: won,
      lost: mistake && mistakes >= state.maxMistakes,
    ));
    if (won) return;
    if (mistake) {
      _feedback(_audio.playErrorSound, _haptic.errorFeedback);
    } else if (hint) {
      _feedback(_audio.playHintSound, _haptic.mediumImpact);
    } else {
      _feedback(_audio.playMoveSound, _haptic.lightImpact);
    }
  }

  List<List<int>> _copyBoard() => [
        for (final row in state.board) List<int>.of(row),
      ];

  void togglePencilMode() {
    if (!_canPlay) return;
    state = state.copyWith(pencilMode: !state.pencilMode);
    unawaited(saveGame());
    _feedback(_audio.playPencilSound, _haptic.lightImpact);
  }

  void undo() => _restoreHistory(undo: true);

  void redo() => _restoreHistory(undo: false);

  void _restoreHistory({required bool undo}) {
    final history = undo ? state.undoStack : state.redoStack;
    if (!_canPlay || history.isEmpty) return;
    final remaining = history.sublist(0, history.length - 1);
    final other = _push(undo ? state.redoStack : state.undoStack);
    state = state.copyWith(
      board: history.last.board,
      pencils: history.last.pencils,
      selected: history.last.selected,
      undoStack: undo ? remaining : other,
      redoStack: undo ? other : remaining,
    );
    unawaited(saveGame());
    _feedback(_audio.playUndoSound, _haptic.lightImpact);
  }

  List<int> get remainingDigits {
    final counts = List.filled(10, 9);
    for (var row = 0; row < 9; row++) {
      for (var col = 0; col < 9; col++) {
        final digit = state.board[row][col];
        if (digit != 0 &&
            (!state.autoCheckEnabled || !isWrong(row, col, digit)) &&
            counts[digit] > 0) {
          counts[digit]--;
        }
      }
    }
    return counts;
  }

  Cell? _revealCell() {
    final [row, col] = state.selected;
    if (!state.isGiven(row, col) && isWrong(row, col, state.board[row][col])) {
      return (row, col);
    }
    for (var r = 0; r < 9; r++) {
      for (var c = 0; c < 9; c++) {
        if (!state.isGiven(r, c) && isWrong(r, c, state.board[r][c])) {
          return (r, c);
        }
      }
    }
    return null;
  }

  GuidedHint? guide() {
    if (!_canPlay) return null;
    final target = _revealCell();
    if (target == null) return null;
    final [row, col] = state.selected;

    // Candidate explanations rely on the entries already on the board.
    for (var r = 0; r < 9; r++) {
      for (var c = 0; c < 9; c++) {
        final digit = state.board[r][c];
        if (digit == 0 || !isWrong(r, c, digit)) continue;
        if (state.autoCheckEnabled) {
          return GuidedHint((
            r,
            c
          ), 'Review the highlighted entry before using a deduction. You can erase it or reveal the correct digit.');
        }
        final openRow = state.board.indexWhere((line) => line.contains(0));
        final openCell =
            openRow == -1 ? target : (openRow, state.board[openRow].indexOf(0));
        return GuidedHint(openCell,
            'Try checking your entries or reveal the highlighted cell.');
      }
    }
    return findGuidedHint(state.board, (row, col)) ??
        GuidedHint(target,
            'There is no single-candidate deduction available. Compare the highlighted cell with its row, column, and box, or reveal its digit.');
  }

  void reveal({Cell? cell}) {
    final solution = _solution;
    if (!_canPlay || solution == null) return;
    final target = cell ?? _revealCell();
    if (target == null) return;
    final (row, col) = target;
    if (!canEdit(row, col) || !isWrong(row, col, state.board[row][col])) return;
    _place(row, col, solution[row][col], hint: true);
  }

  void clearCell(int row, int col) {
    if (!canEdit(row, col)) return;
    final key = '$row,$col';
    if (state.board[row][col] == 0 && !state.pencils.containsKey(key)) return;
    final board = _copyBoard();
    board[row][col] = 0;
    final pencils = Map<String, List<int>>.of(state.pencils)..remove(key);
    _commit(state.copyWith(board: board, pencils: pencils));
    _feedback(_audio.playUndoSound, _haptic.lightImpact);
  }

  Future<void> _updateStatsOnWin(GameState completed) async {
    final stats = await _persistence.loadStats();
    final time = completed.elapsedSeconds == 0 ? 1 : completed.elapsedSeconds;
    final bestTimeKey = 'best_${completed.difficulty}';
    final currentBest = stats[bestTimeKey] as int? ?? 0;
    if (currentBest == 0 || time < currentBest) stats[bestTimeKey] = time;

    final now = DateTime.now();
    final today = now.toIso8601String().split('T').first;
    final yesterday = DateTime(now.year, now.month, now.day - 1)
        .toIso8601String()
        .split('T')
        .first;
    final lastDate = stats['last_date'];
    if (lastDate != today) {
      stats['streak'] =
          lastDate == yesterday ? (stats['streak'] as int) + 1 : 1;
    }
    stats['last_date'] = today;
    stats['total'] = (stats['total'] as int? ?? 0) + 1;
    await _persistence.saveStats(stats);
  }

  void stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> pauseGame() {
    stopTimer();
    if (!_canPlay) return _writes;
    state = state.copyWith(isPaused: true);
    return saveGame();
  }

  void resumeGame() {
    if (!state.hasPuzzle || state.isFinished || _timer != null) return;
    state = state.copyWith(isPaused: false, pauseStartTime: null);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      state = state.copyWith(elapsedSeconds: state.elapsedSeconds + 1);
    });
  }

  @override
  void dispose() {
    stopTimer();
    unawaited(_audio.dispose());
    super.dispose();
  }
}
