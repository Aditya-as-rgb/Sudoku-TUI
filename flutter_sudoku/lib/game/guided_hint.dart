typedef Cell = (int row, int col);

class GuidedHint {
  const GuidedHint(this.cell, this.explanation);

  final Cell cell;
  final String explanation;
}

const _digits = {1, 2, 3, 4, 5, 6, 7, 8, 9};

List<(String, List<Cell>)> _units(int row, int col) {
  final boxRow = row ~/ 3 * 3;
  final boxCol = col ~/ 3 * 3;
  return [
    ('row ${row + 1}', [for (var c = 0; c < 9; c++) (row, c)]),
    ('column ${col + 1}', [for (var r = 0; r < 9; r++) (r, col)]),
    (
      '3×3 box',
      [
        for (var r = boxRow; r < boxRow + 3; r++)
          for (var c = boxCol; c < boxCol + 3; c++) (r, c),
      ]
    ),
  ];
}

GuidedHint? findGuidedHint(List<List<int>> board, Cell preferred) {
  final candidates = <Cell, Set<int>>{};
  final empty = [
    if (board[preferred.$1][preferred.$2] == 0) preferred,
    for (var r = 0; r < 9; r++)
      for (var c = 0; c < 9; c++)
        if (board[r][c] == 0 && (r, c) != preferred) (r, c),
  ];
  for (final cell in empty) {
    final possible = {..._digits};
    final reasons = <String>[];
    for (final (name, cells) in _units(cell.$1, cell.$2)) {
      final blocked = {
        for (final (r, c) in cells)
          if (possible.contains(board[r][c])) board[r][c],
      }.toList()
        ..sort();
      if (blocked.isEmpty) continue;
      possible.removeAll(blocked);
      reasons.add('${blocked.join(', ')} in $name');
    }
    if (possible.length == 1) {
      return GuidedHint(
        cell,
        'The highlighted cell sees ${reasons.join(', ')}. '
        'Only ${possible.single} can go here.',
      );
    }
    candidates[cell] = possible;
  }

  for (final cell in empty) {
    for (final (name, cells) in _units(cell.$1, cell.$2)) {
      for (final digit in candidates[cell]!) {
        if (cells.any((other) =>
            other != cell && (candidates[other]?.contains(digit) ?? false))) {
          continue;
        }
        return GuidedHint(
          cell,
          'The highlighted cell is the only place for $digit in $name. '
          'Every other open cell there already sees a $digit in its row, column, or box.',
        );
      }
    }
  }
  return null;
}
