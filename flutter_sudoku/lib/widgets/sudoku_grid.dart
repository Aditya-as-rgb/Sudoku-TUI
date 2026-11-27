import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sudoku_flutter/game/game_state.dart';
import 'package:sudoku_flutter/theme/app_theme.dart';

class SudokuGrid extends ConsumerWidget {
  const SudokuGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameStateProvider);
    final controller = ref.read(gameStateProvider.notifier);
    final colors = context.sudokuColors;
    final [selectedRow, selectedCol] = game.selected;
    final selectedValue = game.board[selectedRow][selectedCol];
    final conflicts = game.conflicts;

    return CustomPaint(
      foregroundPainter: _GridLines(colors),
      child: GridView.builder(
        padding: EdgeInsets.zero,
        primary: false,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 9),
        itemCount: 81,
        itemBuilder: (context, index) {
          final row = index ~/ 9;
          final col = index % 9;
          final value = game.board[row][col];
          final given = game.isGiven(row, col);
          final selected = row == selectedRow && col == selectedCol;
          final error = game.autoCheckEnabled &&
              !given &&
              value != 0 &&
              (conflicts.contains((row, col)) ||
                  controller.isWrong(row, col, value));
          final peer = row == selectedRow ||
              col == selectedCol ||
              (row ~/ 3 == selectedRow ~/ 3 && col ~/ 3 == selectedCol ~/ 3);
          final marks = game.pencils['$row,$col'] ?? const <int>[];
          final background = switch ((
            selected,
            error,
            value != 0 && value == selectedValue,
            peer
          )) {
            (true, _, _, _) => colors.selectedCell,
            (_, true, _, _) => Color.alphaBlend(
                colors.errorText.withValues(alpha: 0.18), colors.cellBg),
            (_, _, true, _) => colors.sameNumberHighlight,
            (_, _, _, true) => colors.peerHighlight,
            _ => colors.cellBg,
          };
          return Semantics(
            label: 'Row ${row + 1}, column ${col + 1}, '
                '${value != 0 ? value : marks.isEmpty ? 'empty' : 'notes ${marks.join(', ')}'}'
                '${given ? ', clue' : ''}${error ? ', incorrect' : ''}',
            selected: selected,
            button: true,
            child: Material(
              color: background,
              child: InkWell(
                onTap: () => controller.selectCell(row, col),
                child: ExcludeSemantics(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cellSize = constraints.maxWidth;
                      if (value != 0) {
                        return Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '$value',
                              style: TextStyle(
                                fontSize: cellSize * 0.58,
                                fontWeight:
                                    given ? FontWeight.w700 : FontWeight.w500,
                                color: error
                                    ? colors.errorText
                                    : given
                                        ? colors.givenText
                                        : colors.userText,
                              ),
                            ),
                          ),
                        );
                      }
                      if (marks.isEmpty) return const SizedBox.shrink();
                      return Column(
                        children: [
                          for (var r = 0; r < 3; r++)
                            Expanded(
                              child: Row(
                                children: [
                                  for (var c = 0; c < 3; c++)
                                    Expanded(
                                      child: Center(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            marks.contains(r * 3 + c + 1)
                                                ? '${r * 3 + c + 1}'
                                                : '',
                                            style: TextStyle(
                                              fontSize: cellSize * 0.20,
                                              color: colors.pencilBtnFg,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GridLines extends CustomPainter {
  const _GridLines(this.colors);

  final SudokuColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final thin = Paint()
      ..color = colors.gridLine.withValues(alpha: 0.65)
      ..strokeWidth = 0.7;
    final thick = Paint()
      ..color = colors.boxLine
      ..strokeWidth = 2.0;
    for (var i = 1; i < 9; i++) {
      final x = size.width * i / 9;
      final y = size.height * i / 9;
      final paint = i % 3 == 0 ? thick : thin;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    canvas.drawRect(
      (Offset.zero & size).deflate(1),
      thick..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _GridLines oldDelegate) =>
      oldDelegate.colors != colors;
}
