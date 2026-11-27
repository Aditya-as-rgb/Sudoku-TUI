import 'package:sudoku_flutter/game/sudoku_validator.dart';

class SudokuSolver {
  // Simple backtracking solver for hint generation
  List<List<int>>? solveSudoku(List<List<int>> board) {
    if (SudokuValidator().findConflicts(board).isNotEmpty) return null;
    final List<List<int>> boardCopy = List.generate(
      9,
      (i) => List.from(board[i]),
    );

    // Use a step counter to prevent infinite loops on unsolvable puzzles
    int steps = 0;
    const int maxSteps = 5000000;

    bool solveWithLimit(List<List<int>> board) {
      if (steps >= maxSteps) return false;

      for (int row = 0; row < 9; row++) {
        for (int col = 0; col < 9; col++) {
          if (board[row][col] == 0) {
            for (int num = 1; num <= 9; num++) {
              if (_isValid(board, row, col, num)) {
                board[row][col] = num;
                steps++;
                if (solveWithLimit(board)) {
                  return true;
                }
                board[row][col] = 0;
              }
            }
            return false;
          }
        }
      }
      return true;
    }

    if (solveWithLimit(boardCopy)) {
      return boardCopy;
    }
    return null;
  }

  bool _isValid(List<List<int>> board, int row, int col, int num) {
    // Check row
    for (int x = 0; x < 9; x++) {
      if (board[row][x] == num) {
        return false;
      }
    }

    // Check column
    for (int x = 0; x < 9; x++) {
      if (board[x][col] == num) {
        return false;
      }
    }

    // Check 3x3 box
    int startRow = row - row % 3;
    int startCol = col - col % 3;
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[startRow + i][startCol + j] == num) {
          return false;
        }
      }
    }

    return true;
  }
}
