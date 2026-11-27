import 'package:flutter/material.dart';

/// Extension to hold all Sudoku-specific colors
@immutable
class SudokuColors extends ThemeExtension<SudokuColors> {
  const SudokuColors({
    required this.boardBg,
    required this.cellBg,
    required this.selectedCell,
    required this.peerHighlight,
    required this.sameNumberHighlight,
    required this.givenText,
    required this.userText,
    required this.errorText,
    required this.gridLine,
    required this.boxLine,
    required this.accent,
    required this.btnBg,
    required this.btnFg,
    required this.delBg,
    required this.delFg,
    required this.pencilBtnFg,
    required this.hintFg,
    required this.titleFg,
    required this.flashOk,
    required this.flashErr,
  });

  final Color boardBg;
  final Color cellBg;
  final Color selectedCell;
  final Color peerHighlight;
  final Color sameNumberHighlight;
  final Color givenText;
  final Color userText;
  final Color errorText;
  final Color gridLine;
  final Color boxLine;
  final Color accent;
  final Color btnBg;
  final Color btnFg;
  final Color delBg;
  final Color delFg;
  final Color pencilBtnFg;
  final Color hintFg;
  final Color titleFg;
  final Color flashOk;
  final Color flashErr;

  @override
  SudokuColors copyWith({
    Color? boardBg,
    Color? cellBg,
    Color? selectedCell,
    Color? peerHighlight,
    Color? sameNumberHighlight,
    Color? givenText,
    Color? userText,
    Color? errorText,
    Color? gridLine,
    Color? boxLine,
    Color? accent,
    Color? btnBg,
    Color? btnFg,
    Color? delBg,
    Color? delFg,
    Color? pencilBtnFg,
    Color? hintFg,
    Color? titleFg,
    Color? flashOk,
    Color? flashErr,
  }) {
    return SudokuColors(
      boardBg: boardBg ?? this.boardBg,
      cellBg: cellBg ?? this.cellBg,
      selectedCell: selectedCell ?? this.selectedCell,
      peerHighlight: peerHighlight ?? this.peerHighlight,
      sameNumberHighlight: sameNumberHighlight ?? this.sameNumberHighlight,
      givenText: givenText ?? this.givenText,
      userText: userText ?? this.userText,
      errorText: errorText ?? this.errorText,
      gridLine: gridLine ?? this.gridLine,
      boxLine: boxLine ?? this.boxLine,
      accent: accent ?? this.accent,
      btnBg: btnBg ?? this.btnBg,
      btnFg: btnFg ?? this.btnFg,
      delBg: delBg ?? this.delBg,
      delFg: delFg ?? this.delFg,
      pencilBtnFg: pencilBtnFg ?? this.pencilBtnFg,
      hintFg: hintFg ?? this.hintFg,
      titleFg: titleFg ?? this.titleFg,
      flashOk: flashOk ?? this.flashOk,
      flashErr: flashErr ?? this.flashErr,
    );
  }

  @override
  SudokuColors lerp(ThemeExtension<SudokuColors>? other, double t) {
    if (other is! SudokuColors) return this;
    return SudokuColors(
      boardBg: Color.lerp(boardBg, other.boardBg, t)!,
      cellBg: Color.lerp(cellBg, other.cellBg, t)!,
      selectedCell: Color.lerp(selectedCell, other.selectedCell, t)!,
      peerHighlight: Color.lerp(peerHighlight, other.peerHighlight, t)!,
      sameNumberHighlight: Color.lerp(sameNumberHighlight, other.sameNumberHighlight, t)!,
      givenText: Color.lerp(givenText, other.givenText, t)!,
      userText: Color.lerp(userText, other.userText, t)!,
      errorText: Color.lerp(errorText, other.errorText, t)!,
      gridLine: Color.lerp(gridLine, other.gridLine, t)!,
      boxLine: Color.lerp(boxLine, other.boxLine, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      btnBg: Color.lerp(btnBg, other.btnBg, t)!,
      btnFg: Color.lerp(btnFg, other.btnFg, t)!,
      delBg: Color.lerp(delBg, other.delBg, t)!,
      delFg: Color.lerp(delFg, other.delFg, t)!,
      pencilBtnFg: Color.lerp(pencilBtnFg, other.pencilBtnFg, t)!,
      hintFg: Color.lerp(hintFg, other.hintFg, t)!,
      titleFg: Color.lerp(titleFg, other.titleFg, t)!,
      flashOk: Color.lerp(flashOk, other.flashOk, t)!,
      flashErr: Color.lerp(flashErr, other.flashErr, t)!,
    );
  }

  /// Tokyo Night theme
  static const SudokuColors tokyoNight = SudokuColors(
    boardBg: Color(0xFF0F101F),
    cellBg: Color(0xFF1A1B2E),
    selectedCell: Color(0xFF454A6C),
    peerHighlight: Color(0xFF242742),
    sameNumberHighlight: Color(0xFF2E3252),
    givenText: Color(0xFFC9CBFF),
    userText: Color(0xFF619A8A),
    errorText: Color(0xFFFF7979),
    gridLine: Color(0xFF676E95),
    boxLine: Color(0xFF676E95),
    accent: Color(0xFF918CFF),
    btnBg: Color(0xFF242742),
    btnFg: Color(0xFFC9CBFF),
    delBg: Color(0xFF803E3E),
    delFg: Color(0xFFFF7979),
    pencilBtnFg: Color(0xFFF5B461),
    hintFg: Color(0xFF918CFF),
    titleFg: Color(0xFF918CFF),
    flashOk: Color(0xFF619A8A),
    flashErr: Color(0xFFFF4545),
  );

  /// Gruvbox Dark theme
  static const SudokuColors gruvboxDark = SudokuColors(
    boardBg: Color(0xFF282828),
    cellBg: Color(0xFF3C3836),
    selectedCell: Color(0xFFD65D0E),
    peerHighlight: Color(0xFF504945),
    sameNumberHighlight: Color(0xFF8C6A43),
    givenText: Color(0xFFEBDBB2),
    userText: Color(0xFFB8BB26),
    errorText: Color(0xFFFB4934),
    gridLine: Color(0xFFD65D0E),
    boxLine: Color(0xFFD65D0E),
    accent: Color(0xFFD65D0E),
    btnBg: Color(0xFF504945),
    btnFg: Color(0xFFEBDBB2),
    delBg: Color(0xCC241D),
    delFg: Color(0xFFFB4934),
    pencilBtnFg: Color(0xFFFE8019),
    hintFg: Color(0xFFD65D0E),
    titleFg: Color(0xFFFE8019),
    flashOk: Color(0xFFB8BB26),
    flashErr: Color(0xFFFB4934),
  );
}

/// Helper extension to access SudokuColors from BuildContext
extension SudokuColorsExtension on BuildContext {
  SudokuColors get sudokuColors => Theme.of(this).extension<SudokuColors>()!;
}