import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sudoku_flutter/game/game_state.dart';
import 'package:sudoku_flutter/theme/app_theme.dart';

class NumberPad extends ConsumerWidget {
  const NumberPad({required this.width, super.key});

  final double width;
  static const singleRowMinWidth = 9 * 52;
  static const double keyHeight = 48;
  static const double rowGap = 2;

  static int columnsFor(double width) => width >= singleRowMinWidth ? 9 : 5;
  static double heightFor(double width) =>
      columnsFor(width) == 9 ? keyHeight : keyHeight * 2 + rowGap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.sudokuColors;
    final game = ref.watch(gameStateProvider);
    final controller = ref.read(gameStateProvider.notifier);
    final [row, col] = game.selected;
    final enabled = controller.canEdit(row, col) &&
        (!game.pencilMode || game.board[row][col] == 0);
    final remaining = controller.remainingDigits;
    final buttonWidth = (width / columnsFor(width)).floorToDouble();
    final keypadColor = game.pencilMode ? colors.pencilBtnFg : colors.btnFg;

    return Wrap(
      alignment: WrapAlignment.center,
      runSpacing: rowGap,
      children: [
        for (var digit = 1; digit <= 9; digit++)
          SizedBox(
            width: buttonWidth,
            height: keyHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FilledButton(
                onPressed: enabled &&
                        (game.pencilMode ||
                            !game.autoCheckEnabled ||
                            remaining[digit] > 0)
                    ? () => controller.input(row, col, digit)
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: game.pencilMode
                      ? Color.alphaBlend(
                          keypadColor.withValues(alpha: 0.13), colors.btnBg)
                      : colors.btnBg,
                  foregroundColor: !game.pencilMode && remaining[digit] == 0
                      ? keypadColor.withValues(alpha: 0.46)
                      : keypadColor,
                  disabledBackgroundColor: colors.cellBg,
                  disabledForegroundColor: keypadColor.withValues(alpha: 0.46),
                  minimumSize: Size.zero,
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: Semantics(
                  label: '$digit, ${remaining[digit]} remaining',
                  excludeSemantics: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$digit',
                            style: const TextStyle(fontSize: 21, height: 1.15)),
                        Text('${remaining[digit]}',
                            style: const TextStyle(fontSize: 11, height: 1.15)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
