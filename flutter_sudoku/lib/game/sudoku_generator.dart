class SudokuGenerator {
  List<List<int>> generateSolution() {
    const int base = 3;
    const int side = base * base;

    // Helper function to generate the pattern
    int pattern(int r, int c) {
      return (base * (r % base) + r ~/ base + c) % side;
    }

    // Randomize rows, columns, and numbers
    final List<int> rB = List.generate(base, (i) => i);
    final List<int> rows = [];
    final List<int> cols = [];
    final List<int> nums = [];

    // Shuffle the base rows/columns
    final List<int> shuffledRB = List.from(rB)..shuffle();
    for (int g in shuffledRB) {
      final List<int> shuffledRBInner = List.from(rB)..shuffle();
      for (int r in shuffledRBInner) {
        rows.add(g * base + r);
      }
    }

    // Shuffle the base columns
    final List<int> shuffledRBCols = List.from(rB)..shuffle();
    for (int g in shuffledRBCols) {
      final List<int> shuffledRBInner = List.from(rB)..shuffle();
      for (int c in shuffledRBInner) {
        cols.add(g * base + c);
      }
    }

    // Shuffle numbers
    for (int i = 1; i <= side; i++) {
      nums.add(i);
    }
    nums.shuffle();

    // Build the solution
    final List<List<int>> solution = List.generate(
      side,
      (_) => List.filled(side, 0),
    );

    for (int r = 0; r < side; r++) {
      for (int c = 0; c < side; c++) {
        solution[rows[r]][cols[c]] = nums[pattern(r, c)];
      }
    }

    return solution;
  }

  List<List<int>> makePuzzle(List<List<int>> solution, String difficulty) {
    const removals = {'easy': 36, 'medium': 46, 'hard': 52, 'expert': 56};
    final target = removals[difficulty] ?? removals['medium']!;
    final positions = [
      for (var row = 0; row < 9; row++)
        for (var col = 0; col < 9; col++) (row, col),
    ];

    var bestPuzzle = solution;
    var bestRemoved = 0;
    // Different removal orders can leave different numbers of necessary clues.
    for (var attempt = 0; attempt < 12; attempt++) {
      positions.shuffle();
      final puzzle = [for (final row in solution) List<int>.of(row)];
      var removed = 0;
      for (final (row, col) in positions) {
        puzzle[row][col] = 0;
        if (countSolutions(puzzle) == 1) {
          if (++removed == target) return puzzle;
        } else {
          puzzle[row][col] = solution[row][col];
        }
      }
      if (removed > bestRemoved) {
        bestPuzzle = puzzle;
        bestRemoved = removed;
      }
    }
    return bestPuzzle;
  }

  // Stops at two because the generator only needs to distinguish uniqueness.
  int countSolutions(List<List<int>> board, {int limit = 2}) {
    // Find empty cell with fewest candidates (MRV heuristic)
    int? bestRow;
    int? bestCol;
    int bestCandidates = 10;
    int bestMask = 0;

    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (board[r][c] == 0) {
          final int mask = _getCandidatesMask(board, r, c);
          final int count = _popcount(mask);
          if (count < bestCandidates) {
            bestCandidates = count;
            bestMask = mask;
            bestRow = r;
            bestCol = c;
            if (count == 1) break; // Can't do better than 1
          }
        }
      }
      if (bestCandidates == 1) break;
    }

    if (bestRow == null) return 1;
    final col = bestCol!;
    int solutions = 0;
    int mask = bestMask;
    while (mask != 0 && solutions < limit) {
      final bit = mask & -mask;
      mask ^= bit;
      board[bestRow][col] = bit.bitLength;
      solutions += countSolutions(board, limit: limit - solutions);
      board[bestRow][col] = 0;
    }
    return solutions;
  }

  // Get bitmask of valid candidates for a cell
  int _getCandidatesMask(List<List<int>> board, int row, int col) {
    int used = 0;

    // Check row
    for (int c = 0; c < 9; c++) {
      if (board[row][c] != 0) {
        used |= 1 << (board[row][c] - 1);
      }
    }

    // Check column
    for (int r = 0; r < 9; r++) {
      if (board[r][col] != 0) {
        used |= 1 << (board[r][col] - 1);
      }
    }

    // Check 3x3 box
    final int boxRow = (row ~/ 3) * 3;
    final int boxCol = (col ~/ 3) * 3;
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (board[boxRow + r][boxCol + c] != 0) {
          used |= 1 << (board[boxRow + r][boxCol + c] - 1);
        }
      }
    }

    // Return available candidates (bits 0-8 represent 1-9)
    return (~used) & 0x1FF;
  }

  int _popcount(int x) {
    int count = 0;
    while (x != 0) {
      count++;
      x &= x - 1;
    }
    return count;
  }
}
