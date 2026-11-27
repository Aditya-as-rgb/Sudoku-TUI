import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_flutter/game/sudoku_solver.dart';
import 'package:sudoku_flutter/game/sudoku_validator.dart';

void main() {
  group('SudokuSolver', () {
    late SudokuSolver solver;

    setUp(() {
      solver = SudokuSolver();
    });

    test('solveSudoku solves a valid easy puzzle', () {
      // A valid easy puzzle (0 represents empty cells)
      final puzzle = [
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

      final solution = solver.solveSudoku(puzzle);

      expect(solution, isNotNull);
      final solved = solution!;
      expect(solved, hasLength(9));

      // Verify the solution is valid
      final validator = SudokuValidator();
      expect(validator.isValidBoard(solved), isTrue);

      // Verify original non-zero values are preserved
      for (int r = 0; r < 9; r++) {
        for (int c = 0; c < 9; c++) {
          if (puzzle[r][c] != 0) {
            expect(solved[r][c], equals(puzzle[r][c]));
          }
        }
      }
    });

    test('solveSudoku returns null for unsolvable puzzle', () {
      // An unsolvable puzzle (contradiction in first row)
      final puzzle = [
        [1, 1, 0, 0, 0, 0, 0, 0, 0], // Two 1's in first row
        [0, 0, 0, 0, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0, 0, 0, 0, 0],
      ];

      final solution = solver.solveSudoku(puzzle);
      expect(solution, isNull);
    });

    test('solveSudoku handles already solved board', () {
      final solvedBoard = [
        [1, 2, 3, 4, 5, 6, 7, 8, 9],
        [4, 5, 6, 7, 8, 9, 1, 2, 3],
        [7, 8, 9, 1, 2, 3, 4, 5, 6],
        [2, 3, 4, 5, 6, 7, 8, 9, 1],
        [5, 6, 7, 8, 9, 1, 2, 3, 4],
        [8, 9, 1, 2, 3, 4, 5, 6, 7],
        [3, 4, 5, 6, 7, 8, 9, 1, 2],
        [6, 7, 8, 9, 1, 2, 3, 4, 5],
        [9, 1, 2, 3, 4, 5, 6, 7, 8],
      ];

      final solution = solver.solveSudoku(solvedBoard);

      expect(solution, isNotNull);
      expect(solution, equals(solvedBoard));
    });

    test('solveSudoku handles valid placements', () {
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

      // Test that placing 4 at (0,2) leads to a solvable puzzle
      final boardWithValidPlacement = List.generate(9, (i) => List.from(board[i]).cast<int>());
      boardWithValidPlacement[0][2] = 4;
      final solutionWithValidPlacement = solver.solveSudoku(boardWithValidPlacement);
      expect(solutionWithValidPlacement, isNotNull);

      // Test that placing 5 at (0,2) leads to an unsolvable puzzle (duplicate in row)
      final boardWithInvalidPlacement = List.generate(9, (i) => List.from(board[i]).cast<int>());
      boardWithInvalidPlacement[0][2] = 5;
      final solutionWithInvalidPlacement = solver.solveSudoku(boardWithInvalidPlacement);
      expect(solutionWithInvalidPlacement, isNull);
    });
  });
}