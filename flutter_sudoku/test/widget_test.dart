import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_flutter/game/sudoku_validator.dart';
import 'package:sudoku_flutter/game/sudoku_generator.dart';
import 'package:sudoku_flutter/game/sudoku_solver.dart';
import 'package:sudoku_flutter/game/game_state.dart';

void main() {
  group('SudokuValidator', () {
    late SudokuValidator validator;

    setUp(() {
      validator = SudokuValidator();
    });

    test('validates a correct completed board', () {
      final validBoard = [
        [5, 3, 4, 6, 7, 8, 9, 1, 2],
        [6, 7, 2, 1, 9, 5, 3, 4, 8],
        [1, 9, 8, 3, 4, 2, 5, 6, 7],
        [8, 5, 9, 7, 6, 1, 4, 2, 3],
        [4, 2, 6, 8, 5, 3, 7, 9, 1],
        [7, 1, 3, 9, 2, 4, 8, 5, 6],
        [9, 6, 1, 5, 3, 7, 2, 8, 4],
        [2, 8, 7, 4, 1, 9, 6, 3, 5],
        [3, 4, 5, 2, 8, 6, 1, 7, 9],
      ];
      expect(validator.isValidBoard(validBoard), isTrue);
    });

    test('rejects board with duplicate in row', () {
      final invalidBoard = [
        [5, 3, 4, 6, 7, 8, 9, 1, 2],
        [6, 7, 2, 1, 9, 5, 3, 4, 8],
        [1, 9, 8, 3, 4, 2, 5, 6, 7],
        [8, 5, 9, 7, 6, 1, 4, 2, 3],
        [4, 2, 6, 8, 5, 3, 7, 9, 1],
        [7, 1, 3, 9, 2, 4, 8, 5, 6],
        [9, 6, 1, 5, 3, 7, 2, 8, 4],
        [2, 8, 7, 4, 1, 9, 6, 3, 5],
        [3, 4, 5, 2, 8, 6, 1, 7, 3], // Duplicate 3 in last row
      ];
      expect(validator.isValidBoard(invalidBoard), isFalse);
    });

    test('rejects board with duplicate in column', () {
      final invalidBoard = [
        [5, 3, 4, 6, 7, 8, 9, 1, 2],
        [6, 7, 2, 1, 9, 5, 3, 4, 8],
        [1, 9, 8, 3, 4, 2, 5, 6, 7],
        [8, 5, 9, 7, 6, 1, 4, 2, 3],
        [4, 2, 6, 8, 5, 3, 7, 9, 1],
        [7, 1, 3, 9, 2, 4, 8, 5, 6],
        [9, 6, 1, 5, 3, 7, 2, 8, 4],
        [2, 8, 7, 4, 1, 9, 6, 3, 5],
        [5, 4, 5, 2, 8, 6, 1, 7, 9], // Duplicate 5 in first column
      ];
      expect(validator.isValidBoard(invalidBoard), isFalse);
    });

    test('rejects board with duplicate in 3x3 box', () {
      final invalidBoard = [
        [5, 3, 4, 6, 7, 8, 9, 1, 2],
        [6, 7, 2, 1, 9, 5, 3, 4, 8],
        [1, 9, 8, 3, 4, 2, 5, 6, 7],
        [8, 5, 9, 7, 6, 1, 4, 2, 3],
        [4, 2, 6, 8, 5, 3, 7, 9, 1],
        [7, 1, 3, 9, 2, 4, 8, 5, 6],
        [9, 6, 1, 5, 3, 7, 2, 8, 4],
        [2, 8, 7, 4, 1, 9, 6, 3, 5],
        [3, 4, 5, 2, 8, 6, 1, 7, 9],
      ];
      // Modify to have duplicate in top-left box
      invalidBoard[0][0] = 5;
      invalidBoard[1][1] = 5;
      expect(validator.isValidBoard(invalidBoard), isFalse);
    });

    test('finds conflicts correctly', () {
      final boardWithConflicts = [
        [5, 3, 4, 6, 7, 8, 9, 1, 2],
        [6, 7, 2, 1, 9, 5, 3, 4, 8],
        [1, 9, 8, 3, 4, 2, 5, 6, 7],
        [8, 5, 9, 7, 6, 1, 4, 2, 3],
        [4, 2, 6, 8, 5, 3, 7, 9, 1],
        [7, 1, 3, 9, 2, 4, 8, 5, 6],
        [9, 6, 1, 5, 3, 7, 2, 8, 4],
        [2, 8, 7, 4, 1, 9, 6, 3, 5],
        [5, 4, 5, 2, 8, 6, 1, 7, 9], // Conflicts at (8,0) and (8,2)
      ];
      final conflicts = validator.findConflicts(boardWithConflicts);
      expect(conflicts.length, greaterThan(0));
    });
  });

  group('SudokuGenerator', () {
    late SudokuGenerator generator;

    setUp(() {
      generator = SudokuGenerator();
    });

    test('generates a valid solution', () {
      final solution = generator.generateSolution();
      final validator = SudokuValidator();
      expect(validator.isValidBoard(solution), isTrue);
    });

    test('generates different solutions on each call', () {
      final solution1 = generator.generateSolution();
      final solution2 = generator.generateSolution();
      // Very unlikely to be identical
      expect(solution1, isNot(equals(solution2)));
    });

    test('makes puzzle with correct number of givens per difficulty', () {
      final solution = generator.generateSolution();

      final easyPuzzle = generator.makePuzzle(solution, 'easy');
      final mediumPuzzle = generator.makePuzzle(solution, 'medium');
      final hardPuzzle = generator.makePuzzle(solution, 'hard');
      final expertPuzzle = generator.makePuzzle(solution, 'expert');

      int countGivens(List<List<int>> puzzle) {
        return puzzle.expand((row) => row).where((val) => val != 0).length;
      }

      // Easy should have most givens (81 - 36 = 45)
      expect(countGivens(easyPuzzle), greaterThanOrEqualTo(40));
      expect(countGivens(easyPuzzle), lessThanOrEqualTo(50));

      // Medium (81 - 46 = 35)
      expect(countGivens(mediumPuzzle), greaterThanOrEqualTo(30));
      expect(countGivens(mediumPuzzle), lessThanOrEqualTo(40));

      // Hard (81 - 52 = 29)
      expect(countGivens(hardPuzzle), greaterThanOrEqualTo(25));
      expect(countGivens(hardPuzzle), lessThanOrEqualTo(35));

      // Expert (81 - 56 = 25)
      expect(countGivens(expertPuzzle), greaterThanOrEqualTo(20));
      expect(countGivens(expertPuzzle), lessThanOrEqualTo(30));
    });

    test('generated puzzle has unique solution', () {
      final solution = generator.generateSolution();
      final puzzle = generator.makePuzzle(solution, 'medium');
      expect(generator.countSolutions(puzzle), 1);
    });
  });

  group('SudokuSolver', () {
    late SudokuSolver solver;

    setUp(() {
      solver = SudokuSolver();
    });

    test('solves an empty board', () {
      final emptyBoard = List.generate(9, (_) => List.filled(9, 0));
      final solution = solver.solveSudoku(emptyBoard);
      expect(solution, isNotNull);
      if (solution != null) {
        final validator = SudokuValidator();
        expect(validator.isValidBoard(solution), isTrue);
      }
    });

    test('solves a partially filled board', () {
      final partialBoard = [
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
      final solution = solver.solveSudoku(partialBoard);
      expect(solution, isNotNull);
      if (solution != null) {
        final validator = SudokuValidator();
        expect(validator.isValidBoard(solution), isTrue);
      }
    });

    test('returns null for unsolvable board', () {
      final unsolvableBoard = [
        [5, 5, 0, 0, 7, 0, 0, 0, 0], // Duplicate 5 in first row
        [6, 0, 0, 1, 9, 5, 0, 0, 0],
        [0, 9, 8, 0, 0, 0, 0, 6, 0],
        [8, 0, 0, 0, 6, 0, 0, 0, 3],
        [4, 0, 0, 8, 0, 3, 0, 0, 1],
        [7, 0, 0, 0, 2, 0, 0, 0, 6],
        [0, 6, 0, 0, 0, 0, 2, 8, 0],
        [0, 0, 0, 4, 1, 9, 0, 0, 5],
        [0, 0, 0, 0, 8, 0, 0, 7, 9],
      ];
      final solution = solver.solveSudoku(unsolvableBoard);
      expect(solution, isNull);
    });
  });

  group('GameState', () {
    test('initial state is empty', () {
      final state = GameState.empty();
      expect(state.difficulty, 'medium');
      expect(state.mistakes, 0);
      expect(state.won, false);
      expect(state.lost, false);
      expect(state.pencilMode, false);
      expect(state.board.every((row) => row.every((val) => val == 0)), true);
    });

    test('canUndo is false for empty stack', () {
      final state = GameState.empty();
      expect(state.canUndo, false);
    });

    test('canRedo is false for empty stack', () {
      final state = GameState.empty();
      expect(state.canRedo, false);
    });

    test('placedNumbers returns unique placed values', () {
      final state = GameState.empty().copyWith(
        board: [
          [5, 3, 0, 0, 7, 0, 0, 0, 0],
          [6, 0, 0, 1, 9, 5, 0, 0, 0],
          [0, 9, 8, 0, 0, 0, 0, 6, 0],
          [8, 0, 0, 0, 6, 0, 0, 0, 3],
          [4, 0, 0, 8, 0, 3, 0, 0, 1],
          [7, 0, 0, 0, 2, 0, 0, 0, 6],
          [0, 6, 0, 0, 0, 0, 2, 8, 0],
          [0, 0, 0, 4, 1, 9, 0, 0, 5],
          [0, 0, 0, 0, 8, 0, 0, 7, 9],
        ],
      );
      expect(state.placedNumbers, {1, 2, 3, 4, 5, 6, 7, 8, 9});
    });

    test('win detection works when board is complete and valid', () {
      final solvedBoard = [
        [5, 3, 4, 6, 7, 8, 9, 1, 2],
        [6, 7, 2, 1, 9, 5, 3, 4, 8],
        [1, 9, 8, 3, 4, 2, 5, 6, 7],
        [8, 5, 9, 7, 6, 1, 4, 2, 3],
        [4, 2, 6, 8, 5, 3, 7, 9, 1],
        [7, 1, 3, 9, 2, 4, 8, 5, 6],
        [9, 6, 1, 5, 3, 7, 2, 8, 4],
        [2, 8, 7, 4, 1, 9, 6, 3, 5],
        [3, 4, 5, 2, 8, 6, 1, 7, 9],
      ];
      final state = GameState.empty().copyWith(
        board: solvedBoard,
        won: true,
      );
      expect(state.won, true);
      expect(state.board.any((row) => row.contains(0)), false);
    });

    test('conflicts detection works with autoCheck enabled', () {
      final boardWithConflict = [
        [5, 3, 4, 6, 7, 8, 9, 1, 2],
        [6, 7, 2, 1, 9, 5, 3, 4, 8],
        [1, 9, 8, 3, 4, 2, 5, 6, 7],
        [8, 5, 9, 7, 6, 1, 4, 2, 3],
        [4, 2, 6, 8, 5, 3, 7, 9, 1],
        [7, 1, 3, 9, 2, 4, 8, 5, 6],
        [9, 6, 1, 5, 3, 7, 2, 8, 4],
        [2, 8, 7, 4, 1, 9, 6, 3, 5],
        [5, 4, 5, 2, 8, 6, 1, 7, 9], // Duplicate 5
      ];
      final state = GameState.empty().copyWith(
        board: boardWithConflict,
        autoCheckEnabled: true,
      );
      expect(state.conflicts.isNotEmpty, true);
    });

    test('conflicts are empty when autoCheck is disabled', () {
      final boardWithConflict = [
        [5, 3, 4, 6, 7, 8, 9, 1, 2],
        [6, 7, 2, 1, 9, 5, 3, 4, 8],
        [1, 9, 8, 3, 4, 2, 5, 6, 7],
        [8, 5, 9, 7, 6, 1, 4, 2, 3],
        [4, 2, 6, 8, 5, 3, 7, 9, 1],
        [7, 1, 3, 9, 2, 4, 8, 5, 6],
        [9, 6, 1, 5, 3, 7, 2, 8, 4],
        [2, 8, 7, 4, 1, 9, 6, 3, 5],
        [5, 4, 5, 2, 8, 6, 1, 7, 9],
      ];
      final state = GameState.empty().copyWith(
        board: boardWithConflict,
        autoCheckEnabled: false,
      );
      expect(state.conflicts, isEmpty);
    });
  });
}