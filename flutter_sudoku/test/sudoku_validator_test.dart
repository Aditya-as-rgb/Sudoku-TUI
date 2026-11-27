import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_flutter/game/sudoku_validator.dart';

void main() {
  group('SudokuValidator', () {
    late SudokuValidator validator;

    setUp(() {
      validator = SudokuValidator();
    });

    test('isValidBoard returns true for valid solved Sudoku', () {
      final validBoard = [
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

      expect(validator.isValidBoard(validBoard), isTrue);
    });

    test('isValidBoard returns false for board with empty cells', () {
      final boardWithEmpty = [
        [1, 2, 3, 4, 5, 6, 7, 8, 9],
        [4, 5, 6, 7, 8, 9, 1, 2, 3],
        [7, 8, 9, 1, 2, 3, 4, 5, 6],
        [2, 3, 4, 5, 6, 7, 8, 9, 1],
        [5, 6, 7, 8, 9, 1, 2, 3, 4],
        [8, 9, 1, 2, 3, 4, 5, 6, 7],
        [3, 4, 5, 6, 7, 8, 9, 1, 2],
        [6, 7, 8, 9, 1, 2, 3, 4, 5],
        [0, 1, 2, 3, 4, 5, 6, 7, 8], // First cell is 0 (empty)
      ];

      expect(validator.isValidBoard(boardWithEmpty), isFalse);
    });

    test('isValidBoard returns false for board with duplicate in row', () {
      final boardWithRowDuplicate = [
        [1, 2, 3, 4, 5, 6, 7, 8, 9],
        [4, 5, 6, 7, 8, 9, 1, 2, 3],
        [7, 8, 9, 1, 2, 3, 4, 5, 6],
        [2, 3, 4, 5, 6, 7, 8, 9, 1],
        [5, 6, 7, 8, 9, 1, 2, 3, 4],
        [8, 9, 1, 2, 3, 4, 5, 6, 7],
        [3, 4, 5, 6, 7, 8, 9, 1, 2],
        [6, 7, 8, 9, 1, 2, 3, 4, 5],
        [9, 1, 2, 3, 4, 5, 6, 7, 1], // Duplicate 1 in last row
      ];

      expect(validator.isValidBoard(boardWithRowDuplicate), isFalse);
    });

    test('isValidBoard returns false for board with duplicate in column', () {
      final boardWithColDuplicate = [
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

      // Introduce a duplicate in first column: change [8][0] from 9 to 1
      boardWithColDuplicate[8][0] = 1; // Now we have two 1's in first column

      expect(validator.isValidBoard(boardWithColDuplicate), isFalse);
    });

    test('isValidBoard returns false for board with duplicate in 3x3 box', () {
      final validBoard = [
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

      // Introduce a duplicate in top-left 3x3 box: change [0][0] from 1 to 4
      // This creates two 4's in the top-left box (at [0][0] and [1][0])
      final boxWithDuplicate = List.generate(9, (i) => List.from(validBoard[i]).cast<int>());
      boxWithDuplicate[0][0] = 4; // Now we have 4 at [0][0] and another 4 at [1][0] in same box

      // The board should be invalid due to the duplicate in the 3x3 box
      expect(validator.isValidBoard(boxWithDuplicate), isFalse);
    });

    test('isValidBoard returns false for board with invalid numbers (<1 or >9)', () {
      final boardWithInvalidNumbers = [
        [1, 2, 3, 4, 5, 6, 7, 8, 9],
        [4, 5, 6, 7, 8, 9, 1, 2, 3],
        [7, 8, 9, 1, 2, 3, 4, 5, 6],
        [2, 3, 4, 5, 6, 7, 8, 9, 1],
        [5, 6, 7, 8, 9, 1, 2, 3, 4],
        [8, 9, 1, 2, 3, 4, 5, 6, 7],
        [3, 4, 5, 6, 7, 8, 9, 1, 2],
        [6, 7, 8, 9, 1, 2, 3, 4, 5],
        [9, 1, 2, 3, 4, 5, 6, 7, 10], // 10 is invalid
      ];

      expect(validator.isValidBoard(boardWithInvalidNumbers), isFalse);
    });

    test('findConflicts returns empty list for valid board', () {
      final validBoard = [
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

      final conflicts = validator.findConflicts(validBoard);
      expect(conflicts, isEmpty);
    });

    test('findConflicts identifies row conflicts', () {
      final boardWithRowConflict = [
        [1, 2, 3, 4, 5, 6, 7, 8, 9],
        [4, 5, 6, 7, 8, 9, 1, 2, 3],
        [7, 8, 9, 1, 2, 3, 4, 5, 6],
        [2, 3, 4, 5, 6, 7, 8, 9, 1],
        [5, 6, 7, 8, 9, 1, 2, 3, 4],
        [8, 9, 1, 2, 3, 4, 5, 6, 7],
        [3, 4, 5, 6, 7, 8, 9, 1, 2],
        [6, 7, 8, 9, 1, 2, 3, 4, 5],
        [9, 1, 2, 3, 4, 5, 6, 7, 1], // Conflict: two 1's in last row
      ];

      final conflicts = validator.findConflicts(boardWithRowConflict);
      expect(conflicts, isNotEmpty);
      // Should find at least one conflict (the duplicate 1's in last row)
      expect(conflicts.length, greaterThanOrEqualTo(2)); // At least two positions reported
    });

    test('findConflicts identifies column conflicts', () {
      final boardWithColConflict = [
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

      // Introduce a column conflict: two 1's in first column
      final colConflictBoard = List.generate(9, (i) => List.from(boardWithColConflict[i]).cast<int>());
      colConflictBoard[0][0] = 1; // Already 1
      colConflictBoard[1][0] = 1; // Now two 1's in first column

      final conflicts = validator.findConflicts(colConflictBoard);
      expect(conflicts, isNotEmpty);
      // Should find positions related to the column conflict
    });

    test('findConflicts identifies box conflicts', () {
      final validBoard = [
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

      // Introduce a box conflict in top-left box
      final boxConflictBoard = List.generate(9, (i) => List.from(validBoard[i]).cast<int>());
      boxConflictBoard[0][0] = 1; // Already 1
      boxConflictBoard[1][1] = 1; // Now two 1's in top-left 3x3 box

      final conflicts = validator.findConflicts(boxConflictBoard);
      expect(conflicts, isNotEmpty);
    });
  });
}

// Extension to test isValidSet directly since it's private
extension SudokuValidatorExtension on SudokuValidator {
  bool isValidSet(List<int> set) {
    // This is a workaround to test the private method
    // In a real scenario, we might use reflection or make the method testable
    final seen = <int>{};
    for (int value in set) {
      if (value < 1 || value > 9) {
        return false;
      }
      if (seen.contains(value)) {
        return false;
      }
      seen.add(value);
    }
    return seen.length == 9;
  }
}