import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sudoku_flutter/game/game_state.dart';
import 'package:sudoku_flutter/theme/app_theme.dart';

class FooterButtons extends ConsumerWidget {
  const FooterButtons({required this.onHint, super.key});

  final VoidCallback onHint;
  static const double height = 48;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.sudokuColors;
    final game = ref.watch(gameStateProvider);
    final controller = ref.read(gameStateProvider.notifier);
    final [row, col] = game.selected;
    final canErase = controller.canEdit(row, col) &&
        (game.board[row][col] != 0 || game.pencils.containsKey('$row,$col'));
    final canPlay = !game.isFinished && !game.isPaused;
    final actions = [
      ('Undo', Icons.undo, canPlay && game.canUndo ? controller.undo : null),
      ('Redo', Icons.redo, canPlay && game.canRedo ? controller.redo : null),
      (
        'Erase',
        Icons.backspace_outlined,
        canErase ? () => controller.clearCell(row, col) : null
      ),
      (
        game.pencilMode ? 'Pencil on' : 'Pencil',
        game.pencilMode ? Icons.edit : Icons.edit_outlined,
        canPlay ? controller.togglePencilMode : null
      ),
      ('Hint', Icons.lightbulb_outline, canPlay ? onHint : null),
    ];

    return Row(
      children: [
        for (final (index, (label, icon, action)) in actions.indexed)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Semantics(
                selected: index == 3 ? game.pencilMode : null,
                child: TextButton(
                  onPressed: action,
                  style: TextButton.styleFrom(
                    foregroundColor: index == 3 && game.pencilMode
                        ? colors.pencilBtnFg
                        : colors.btnFg,
                    backgroundColor: index == 3 && game.pencilMode
                        ? colors.pencilBtnFg.withValues(alpha: 0.15)
                        : null,
                    minimumSize: const Size(0, height),
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 22),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child:
                            Text(label, style: const TextStyle(fontSize: 11)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
