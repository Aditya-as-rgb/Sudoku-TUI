import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_flutter/game/sudoku_generator.dart';
import 'package:sudoku_flutter/game/sudoku_validator.dart';

void main() {
  group('SudokuGenerator', () {
    late SudokuGenerator generator;

    setUp(() {
      generator = SudokuGenerator();
    });

    test('generateSolution returns a valid 9x9 grid', () {
      final solution = generator.generateSolution();

      expect(solution, hasLength(9));
      for (final row in solution) {
        expect(row, hasLength(9));
        for (final cell in row) {
          expect(cell, isNot(equals(0)));
          expect(cell, isIn([1, 2, 3, 4, 5, 6, 7, 8, 9]));
        }
      }
    });

    test('generateSolution produces a valid Sudoku solution', () {
      final solution = generator.generateSolution();
      final validator = SudokuValidator(); // Assuming we can import this

      // Check that it's a valid complete Sudoku board
      expect(validator.isValidBoard(solution), isTrue);
    });

    test('makePuzzle creates a puzzle with correct number of empty cells', () {
      final solution = generator.generateSolution();

      // Test each difficulty level
      final List<List<dynamic>> testCases = [
        ['easy', 36],
        ['medium', 46],
        ['hard', 52],
        ['expert', 56],
      ];

      for (final testCase in testCases) {
        final difficulty = testCase[0] as String;
        final expectedEmpty = testCase[1] as int;

        final puzzle = generator.makePuzzle(solution, difficulty);

        int emptyCount = 0;
        for (int r = 0; r < 9; r++) {
          for (int c = 0; c < 9; c++) {
            if (puzzle[r][c] == 0) {
              emptyCount++;
            }
          }
        }

        expect(emptyCount, equals(expectedEmpty),
            reason: 'Failed for difficulty: $difficulty');
      }
    });

    test('makePuzzle maintains values from solution where not removed', () {
      final solution = generator.generateSolution();
      final puzzle = generator.makePuzzle(solution, 'easy');

      for (int r = 0; r < 9; r++) {
        for (int c = 0; c < 9; c++) {
          if (puzzle[r][c] != 0) {
            expect(puzzle[r][c], equals(solution[r][c]));
          }
        }
      }
    });

    test('makePuzzle with unknown difficulty defaults to medium', () {
      final solution = generator.generateSolution();
      final puzzle = generator.makePuzzle(solution, 'unknown');

      int emptyCount = 0;
      for (int r = 0; r < 9; r++) {
        for (int c = 0; c < 9; c++) {
          if (puzzle[r][c] == 0) {
            emptyCount++;
          }
        }
      }

      // Should be same as medium (46 empty cells)
      expect(emptyCount, equals(46));
    });
  });
}