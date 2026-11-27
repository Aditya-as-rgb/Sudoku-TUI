import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sudoku_flutter/app.dart';
import 'package:sudoku_flutter/game/game_state.dart';
import 'package:sudoku_flutter/game/guided_hint.dart';
import 'package:sudoku_flutter/game/sudoku_solver.dart';
import 'package:sudoku_flutter/screens/menu_screen.dart';
import 'package:sudoku_flutter/storage/persistence.dart';
import 'package:sudoku_flutter/widgets/number_pad.dart';
import 'package:sudoku_flutter/widgets/sudoku_grid.dart';

void main() {
  late Directory dataDirectory;

  setUp(() async {
    dataDirectory = await Directory.systemTemp.createTemp('sudoku-test-');
    Hive.init(dataDirectory.path);
    SharedPreferences.setMockInitialValues({});
    await saveTestSettings();
  });

  tearDown(() async {
    await Hive.close();
    await dataDirectory.delete(recursive: true);
  });

  test('restores editable entries, notes and history from disk', () async {
    final app = ProviderContainer();
    final game = app.read(gameStateProvider.notifier);
    await game.ready;
    game.startNewGame('medium');
    final start = app.read(gameStateProvider);
    final [row, col] = start.selected;
    final solution = SudokuSolver().solveSudoku(start.puzzle)!;
    final correct = solution[row][col];
    final wrong = correct % 9 + 1;

    game.togglePencilMode();
    game.input(row, col, wrong);
    game.input(row, col, correct);
    game.input(row, col, wrong);
    expect(app.read(gameStateProvider).pencils['$row,$col'], [correct]);
    game.togglePencilMode();
    game.input(row, col, wrong);
    expect(app.read(gameStateProvider).mistakes, 1);
    expect(app.read(gameStateProvider).pencils, isEmpty);
    await game.pauseGame();
    app.dispose();
    await Hive.close();
    Hive.init(dataDirectory.path);

    final restoredApp = ProviderContainer();
    addTearDown(restoredApp.dispose);
    final restored = restoredApp.read(gameStateProvider.notifier);
    await restored.ready;
    restored.resumeGame();
    expect(restoredApp.read(gameStateProvider).board[row][col], wrong);
    restored.undo();
    expect(restoredApp.read(gameStateProvider).pencils['$row,$col'], [correct]);
    restored.redo();
    expect(restoredApp.read(gameStateProvider).board[row][col], wrong);
    restored.reveal();
    expect(restoredApp.read(gameStateProvider).board[row][col], correct);
    expect(restoredApp.read(gameStateProvider).hintsUsed, 1);
    restored.clearCell(row, col);
    expect(restoredApp.read(gameStateProvider).board[row][col], 0);
    await restored.pauseGame();
  });

  test('legacy saves recover clues from the first undo entry', () async {
    final app = ProviderContainer();
    final game = app.read(gameStateProvider.notifier);
    await game.ready;
    game.startNewGame('easy');
    final original = app.read(gameStateProvider);
    final [row, col] = original.selected;
    game.reveal();
    final played = app.read(gameStateProvider);
    await game.pauseGame();
    app.dispose();

    final legacy = jsonDecode(jsonEncode(played)) as Map<String, dynamic>;
    legacy.remove('puzzle');
    final box = await Hive.openBox('ongoingGameBox');
    await box.put('gameState', legacy);
    await Hive.close();
    Hive.init(dataDirectory.path);

    final restored = await PersistenceService().loadOngoingGame();
    expect(restored?.puzzle, original.board);
    expect(restored?.isGiven(row, col), isFalse);
    expect(restored?.board[row][col], played.board[row][col]);
  });

  test('solving records one win and clears the saved game', () async {
    final app = ProviderContainer();
    addTearDown(app.dispose);
    final game = app.read(gameStateProvider.notifier);
    await game.ready;
    await game.updateSettings({'auto_check': false});
    game.startNewGame('easy');
    final puzzle = app.read(gameStateProvider).puzzle;
    final solution = SudokuSolver().solveSudoku(puzzle)!;
    final [row, col] = app.read(gameStateProvider).selected;
    game.input(row, col, solution[row][col] % 9 + 1);
    expect(app.read(gameStateProvider).mistakes, 0);
    expect(app.read(gameStateProvider).conflicts, isEmpty);

    for (var r = 0; r < 9; r++) {
      for (var c = 0; c < 9; c++) {
        game.input(r, c, solution[r][c]);
      }
    }

    expect(app.read(gameStateProvider).won, isTrue);
    game.undo();
    game.reveal();
    expect(app.read(gameStateProvider).won, isTrue);
    await game.statsSaved;
    await game.pauseGame();
    expect((await PersistenceService().loadStats())['total'], 1);
    expect(await PersistenceService().loadOngoingGame(), isNull);
  });

  test('digit counts follow correct entries and undo', () async {
    final app = ProviderContainer();
    addTearDown(app.dispose);
    final game = app.read(gameStateProvider.notifier);
    await game.ready;
    game.startNewGame('medium');
    final initial = app.read(gameStateProvider);
    final [row, col] = initial.selected;
    final correct = SudokuSolver().solveSudoku(initial.puzzle)![row][col];
    final wrong = correct % 9 + 1;
    final counts = game.remainingDigits;

    game.input(row, col, wrong);
    expect(game.remainingDigits, counts);
    game.input(row, col, correct);
    expect(game.remainingDigits[correct], counts[correct] - 1);
    game.undo();
    expect(game.remainingDigits, counts);
    await game.pauseGame();
  });

  test('guided hints explain the candidates ruled out by the board', () {
    final board = [
      [5, 3, 0, 0, 7, 0, 0, 0, 0],
      [6, 0, 0, 1, 9, 5, 0, 0, 0],
      [0, 9, 8, 0, 0, 0, 0, 6, 0],
      [8, 0, 0, 0, 6, 0, 0, 0, 3],
      [4, 0, 0, 8, 0, 3, 0, 0, 1],
      [7, 0, 0, 0, 2, 0, 0, 0, 6],
      [0, 6, 0, 0, 0, 0, 2, 8, 0],
      [0, 0, 0, 4, 1, 9, 0, 0, 5],
      [0, 0, 0, 0, 8, 0, 0, 7, 9],
    ];
    final hint = findGuidedHint(board, (4, 4));
    expect(hint?.cell, (4, 4));
    expect(hint?.explanation, contains('row 5'));
    expect(hint?.explanation, contains('column 5'));
    expect(hint?.explanation, contains('Only 5 can go here'));
    expect(board[4][4], 0);
  });

  testWidgets('keypad anchors, pencil mode, pause, and reveal work together',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final app = ProviderContainer(overrides: [
      gameStateProvider.overrideWith(
        (ref) => GameStateNotifier(persistence: _MemoryPersistence()),
      ),
      statsProvider.overrideWith((ref) async => {}),
    ]);
    final game = app.read(gameStateProvider.notifier);
    addTearDown(app.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: app,
      child: const SudokuApp(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Easy'));
    await tester.pumpAndSettle();

    final keypad = find.byType(NumberPad);
    final keys =
        find.descendant(of: keypad, matching: find.byType(FilledButton));
    expect(keys, findsNWidgets(9));
    expect(tester.getSize(keypad).height, 98);
    expect(tester.getBottomRight(keypad).dy, closeTo(632, 1));
    final boardTop = tester.getTopLeft(find.byType(SudokuGrid)).dy;
    await tester.binding.setSurfaceSize(const Size(360, 900));
    await tester.pumpAndSettle();
    expect(tester.getBottomRight(keypad).dy, closeTo(892, 1));
    expect(tester.getTopLeft(find.byType(SudokuGrid)).dy, boardTop);
    expect(tester.takeException(), isNull);

    final initial = app.read(gameStateProvider);
    final solution = SudokuSolver().solveSudoku(initial.puzzle)!;
    final [firstRow, firstCol] = initial.selected;
    final digit = solution[firstRow][firstCol];
    for (var r = 0; r < 9; r++) {
      for (var c = 0; c < 9; c++) {
        if (solution[r][c] == digit) game.input(r, c, digit);
      }
    }
    final currentBoard = app.read(gameStateProvider).board;
    final emptyRow = currentBoard.indexWhere((row) => row.contains(0));
    final emptyCol = currentBoard[emptyRow].indexOf(0);
    game.selectCell(emptyRow, emptyCol);
    await tester.pump();
    final completedKey = find.ancestor(
      of: find.byWidgetPredicate((widget) =>
          widget is Semantics &&
          widget.properties.label == '$digit, 0 remaining'),
      matching: find.byType(FilledButton),
    );
    expect(tester.widget<FilledButton>(completedKey).onPressed, isNull);
    await tester.tap(find.text('Pencil'));
    await tester.pumpAndSettle();
    expect(find.text('Pencil on'), findsOneWidget);
    expect(tester.widget<FilledButton>(completedKey).onPressed, isNotNull);
    await tester.tap(completedKey);
    expect(app.read(gameStateProvider).pencils['$emptyRow,$emptyCol'], [digit]);

    await tester.tap(find.byTooltip('Pause timer'));
    await tester.pumpAndSettle();
    final pausedSeconds = app.read(gameStateProvider).elapsedSeconds;
    expect(find.byType(SudokuGrid), findsNothing);
    expect(keypad, findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 3));
    expect(app.read(gameStateProvider).elapsedSeconds, pausedSeconds);
    expect(find.byType(SudokuGrid), findsNothing);
    await tester.tap(find.text('Resume puzzle'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    expect(
        app.read(gameStateProvider).elapsedSeconds, greaterThan(pausedSeconds));

    final board = app.read(gameStateProvider).board;
    final target = game.guide()!.cell;
    await tester.tap(find.text('Hint'));
    await tester.pumpAndSettle();
    expect(app.read(gameStateProvider).board, board);
    expect(app.read(gameStateProvider).selected, [target.$1, target.$2]);
    expect(app.read(gameStateProvider).hintsUsed, 0);
    await tester.tap(find.text('Reveal'));
    await tester.pumpAndSettle();
    expect(app.read(gameStateProvider).hintsUsed, 1);
    await tester.tap(find.byTooltip('Back to menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save and exit'));
    await tester.pumpAndSettle();
    expect(find.text('Continue puzzle'), findsOneWidget);
    await tester.tap(find.text('Continue puzzle'));
    await tester.pumpAndSettle();
    expect(keypad, findsOneWidget);
    expect(app.read(gameStateProvider).hintsUsed, 1);
    await game.pauseGame();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

Future<void> saveTestSettings() => PersistenceService().saveSettings({
      'sound': false,
      'haptic': false,
    });

class _MemoryPersistence extends PersistenceService {
  GameState? saved;

  @override
  Future<Map<String, dynamic>> loadSettings() async => {
        'sound': false,
        'haptic': false,
      };

  @override
  Future<GameState?> loadOngoingGame() async => saved;

  @override
  Future<void> saveOngoingGame(GameState gameState) async => saved = gameState;
}
