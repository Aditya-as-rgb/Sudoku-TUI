class SudokuValidator {
  // Validate if a completed board is valid Sudoku
  bool isValidBoard(List<List<int>> board) {
    // Check if board is complete (no zeros)
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (board[r][c] == 0) {
          return false; // Board not complete
        }
      }
    }

    // Check rows
    for (int r = 0; r < 9; r++) {
      if (!_isValidSet(board[r])) {
        return false;
      }
    }

    // Check columns
    for (int c = 0; c < 9; c++) {
      final List<int> column = [];
      for (int r = 0; r < 9; r++) {
        column.add(board[r][c]);
      }
      if (!_isValidSet(column)) {
        return false;
      }
    }

    // Check 3x3 boxes
    for (int boxRow = 0; boxRow < 9; boxRow += 3) {
      for (int boxCol = 0; boxCol < 9; boxCol += 3) {
        final List<int> box = [];
        for (int r = 0; r < 3; r++) {
          for (int c = 0; c < 3; c++) {
            box.add(board[boxRow + r][boxCol + c]);
          }
        }
        if (!_isValidSet(box)) {
          return false;
        }
      }
    }

    return true;
  }

  bool _isValidSet(List<int> set) {
    final Set<int> seen = {};
    for (int value in set) {
      if (value < 1 || value > 9) {
        return false; // Invalid value
      }
      if (seen.contains(value)) {
        return false; // Duplicate found
      }
      seen.add(value);
    }
    return seen.length == 9; // Should have exactly 9 unique values (1-9)
  }

  // Find conflicts in a board (returns list of conflicting positions)
  List<List<int>> findConflicts(List<List<int>> board) {
    final List<List<int>> conflicts = [];

    // Check rows
    for (int r = 0; r < 9; r++) {
      final Map<int, List<int>> positions = {};
      for (int c = 0; c < 9; c++) {
        final int value = board[r][c];
        if (value != 0) {
          if (!positions.containsKey(value)) {
            positions[value] = [];
          }
          positions[value]!.add(r);
          positions[value]!.add(c);
        }
      }
      positions.forEach((value, posList) {
        if (posList.length > 2) {
          // Found duplicates in this row
          for (int i = 0; i < posList.length; i += 2) {
            conflicts.add([posList[i], posList[i + 1]]);
          }
        }
      });
    }

    // Check columns
    for (int c = 0; c < 9; c++) {
      final Map<int, List<int>> positions = {};
      for (int r = 0; r < 9; r++) {
        final int value = board[r][c];
        if (value != 0) {
          if (!positions.containsKey(value)) {
            positions[value] = [];
          }
          positions[value]!.add(r);
          positions[value]!.add(c);
        }
      }
      positions.forEach((value, posList) {
        if (posList.length > 2) {
          // Found duplicates in this column
          for (int i = 0; i < posList.length; i += 2) {
            conflicts.add([posList[i], posList[i + 1]]);
          }
        }
      });
    }

    // Check 3x3 boxes
    for (int boxRow = 0; boxRow < 9; boxRow += 3) {
      for (int boxCol = 0; boxCol < 9; boxCol += 3) {
        final Map<int, List<int>> positions = {};
        for (int r = 0; r < 3; r++) {
          for (int c = 0; c < 3; c++) {
            final int value = board[boxRow + r][boxCol + c];
            if (value != 0) {
              if (!positions.containsKey(value)) {
                positions[value] = [];
              }
              positions[value]!.add(boxRow + r);
              positions[value]!.add(boxCol + c);
            }
          }
        }
        positions.forEach((value, posList) {
          if (posList.length > 2) {
            // Found duplicates in this box
            for (int i = 0; i < posList.length; i += 2) {
              conflicts.add([posList[i], posList[i + 1]]);
            }
          }
        });
      }
    }

    return conflicts;
  }
}