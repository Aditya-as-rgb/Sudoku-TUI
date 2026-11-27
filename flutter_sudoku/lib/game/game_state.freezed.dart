// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'game_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

GameState _$GameStateFromJson(Map<String, dynamic> json) {
  return _GameState.fromJson(json);
}

/// @nodoc
mixin _$GameState {
  String get difficulty => throw _privateConstructorUsedError;
  List<List<int>> get board => throw _privateConstructorUsedError;
  List<List<int>> get puzzle => throw _privateConstructorUsedError;
  Map<String, List<int>> get pencils =>
      throw _privateConstructorUsedError; // Stored as "row,col": [marks]
  List<int> get selected => throw _privateConstructorUsedError; // [row, col]
  bool get pencilMode => throw _privateConstructorUsedError;
  int get mistakes => throw _privateConstructorUsedError;
  int get maxMistakes => throw _privateConstructorUsedError;
  bool get won => throw _privateConstructorUsedError;
  bool get lost => throw _privateConstructorUsedError;
  DateTime get startTime => throw _privateConstructorUsedError;
  int get hintsUsed => throw _privateConstructorUsedError;
  List<GameState> get undoStack => throw _privateConstructorUsedError;
  List<GameState> get redoStack => throw _privateConstructorUsedError;
  bool get autoCheckEnabled => throw _privateConstructorUsedError;
  int get elapsedSeconds => throw _privateConstructorUsedError;
  bool get isPaused => throw _privateConstructorUsedError;
  DateTime? get pauseStartTime => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $GameStateCopyWith<GameState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GameStateCopyWith<$Res> {
  factory $GameStateCopyWith(GameState value, $Res Function(GameState) then) =
      _$GameStateCopyWithImpl<$Res, GameState>;
  @useResult
  $Res call(
      {String difficulty,
      List<List<int>> board,
      List<List<int>> puzzle,
      Map<String, List<int>> pencils,
      List<int> selected,
      bool pencilMode,
      int mistakes,
      int maxMistakes,
      bool won,
      bool lost,
      DateTime startTime,
      int hintsUsed,
      List<GameState> undoStack,
      List<GameState> redoStack,
      bool autoCheckEnabled,
      int elapsedSeconds,
      bool isPaused,
      DateTime? pauseStartTime});
}

/// @nodoc
class _$GameStateCopyWithImpl<$Res, $Val extends GameState>
    implements $GameStateCopyWith<$Res> {
  _$GameStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? difficulty = null,
    Object? board = null,
    Object? puzzle = null,
    Object? pencils = null,
    Object? selected = null,
    Object? pencilMode = null,
    Object? mistakes = null,
    Object? maxMistakes = null,
    Object? won = null,
    Object? lost = null,
    Object? startTime = null,
    Object? hintsUsed = null,
    Object? undoStack = null,
    Object? redoStack = null,
    Object? autoCheckEnabled = null,
    Object? elapsedSeconds = null,
    Object? isPaused = null,
    Object? pauseStartTime = freezed,
  }) {
    return _then(_value.copyWith(
      difficulty: null == difficulty
          ? _value.difficulty
          : difficulty // ignore: cast_nullable_to_non_nullable
              as String,
      board: null == board
          ? _value.board
          : board // ignore: cast_nullable_to_non_nullable
              as List<List<int>>,
      puzzle: null == puzzle
          ? _value.puzzle
          : puzzle // ignore: cast_nullable_to_non_nullable
              as List<List<int>>,
      pencils: null == pencils
          ? _value.pencils
          : pencils // ignore: cast_nullable_to_non_nullable
              as Map<String, List<int>>,
      selected: null == selected
          ? _value.selected
          : selected // ignore: cast_nullable_to_non_nullable
              as List<int>,
      pencilMode: null == pencilMode
          ? _value.pencilMode
          : pencilMode // ignore: cast_nullable_to_non_nullable
              as bool,
      mistakes: null == mistakes
          ? _value.mistakes
          : mistakes // ignore: cast_nullable_to_non_nullable
              as int,
      maxMistakes: null == maxMistakes
          ? _value.maxMistakes
          : maxMistakes // ignore: cast_nullable_to_non_nullable
              as int,
      won: null == won
          ? _value.won
          : won // ignore: cast_nullable_to_non_nullable
              as bool,
      lost: null == lost
          ? _value.lost
          : lost // ignore: cast_nullable_to_non_nullable
              as bool,
      startTime: null == startTime
          ? _value.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      hintsUsed: null == hintsUsed
          ? _value.hintsUsed
          : hintsUsed // ignore: cast_nullable_to_non_nullable
              as int,
      undoStack: null == undoStack
          ? _value.undoStack
          : undoStack // ignore: cast_nullable_to_non_nullable
              as List<GameState>,
      redoStack: null == redoStack
          ? _value.redoStack
          : redoStack // ignore: cast_nullable_to_non_nullable
              as List<GameState>,
      autoCheckEnabled: null == autoCheckEnabled
          ? _value.autoCheckEnabled
          : autoCheckEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      elapsedSeconds: null == elapsedSeconds
          ? _value.elapsedSeconds
          : elapsedSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      isPaused: null == isPaused
          ? _value.isPaused
          : isPaused // ignore: cast_nullable_to_non_nullable
              as bool,
      pauseStartTime: freezed == pauseStartTime
          ? _value.pauseStartTime
          : pauseStartTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$GameStateImplCopyWith<$Res>
    implements $GameStateCopyWith<$Res> {
  factory _$$GameStateImplCopyWith(
          _$GameStateImpl value, $Res Function(_$GameStateImpl) then) =
      __$$GameStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String difficulty,
      List<List<int>> board,
      List<List<int>> puzzle,
      Map<String, List<int>> pencils,
      List<int> selected,
      bool pencilMode,
      int mistakes,
      int maxMistakes,
      bool won,
      bool lost,
      DateTime startTime,
      int hintsUsed,
      List<GameState> undoStack,
      List<GameState> redoStack,
      bool autoCheckEnabled,
      int elapsedSeconds,
      bool isPaused,
      DateTime? pauseStartTime});
}

/// @nodoc
class __$$GameStateImplCopyWithImpl<$Res>
    extends _$GameStateCopyWithImpl<$Res, _$GameStateImpl>
    implements _$$GameStateImplCopyWith<$Res> {
  __$$GameStateImplCopyWithImpl(
      _$GameStateImpl _value, $Res Function(_$GameStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? difficulty = null,
    Object? board = null,
    Object? puzzle = null,
    Object? pencils = null,
    Object? selected = null,
    Object? pencilMode = null,
    Object? mistakes = null,
    Object? maxMistakes = null,
    Object? won = null,
    Object? lost = null,
    Object? startTime = null,
    Object? hintsUsed = null,
    Object? undoStack = null,
    Object? redoStack = null,
    Object? autoCheckEnabled = null,
    Object? elapsedSeconds = null,
    Object? isPaused = null,
    Object? pauseStartTime = freezed,
  }) {
    return _then(_$GameStateImpl(
      difficulty: null == difficulty
          ? _value.difficulty
          : difficulty // ignore: cast_nullable_to_non_nullable
              as String,
      board: null == board
          ? _value._board
          : board // ignore: cast_nullable_to_non_nullable
              as List<List<int>>,
      puzzle: null == puzzle
          ? _value._puzzle
          : puzzle // ignore: cast_nullable_to_non_nullable
              as List<List<int>>,
      pencils: null == pencils
          ? _value._pencils
          : pencils // ignore: cast_nullable_to_non_nullable
              as Map<String, List<int>>,
      selected: null == selected
          ? _value._selected
          : selected // ignore: cast_nullable_to_non_nullable
              as List<int>,
      pencilMode: null == pencilMode
          ? _value.pencilMode
          : pencilMode // ignore: cast_nullable_to_non_nullable
              as bool,
      mistakes: null == mistakes
          ? _value.mistakes
          : mistakes // ignore: cast_nullable_to_non_nullable
              as int,
      maxMistakes: null == maxMistakes
          ? _value.maxMistakes
          : maxMistakes // ignore: cast_nullable_to_non_nullable
              as int,
      won: null == won
          ? _value.won
          : won // ignore: cast_nullable_to_non_nullable
              as bool,
      lost: null == lost
          ? _value.lost
          : lost // ignore: cast_nullable_to_non_nullable
              as bool,
      startTime: null == startTime
          ? _value.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      hintsUsed: null == hintsUsed
          ? _value.hintsUsed
          : hintsUsed // ignore: cast_nullable_to_non_nullable
              as int,
      undoStack: null == undoStack
          ? _value._undoStack
          : undoStack // ignore: cast_nullable_to_non_nullable
              as List<GameState>,
      redoStack: null == redoStack
          ? _value._redoStack
          : redoStack // ignore: cast_nullable_to_non_nullable
              as List<GameState>,
      autoCheckEnabled: null == autoCheckEnabled
          ? _value.autoCheckEnabled
          : autoCheckEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      elapsedSeconds: null == elapsedSeconds
          ? _value.elapsedSeconds
          : elapsedSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      isPaused: null == isPaused
          ? _value.isPaused
          : isPaused // ignore: cast_nullable_to_non_nullable
              as bool,
      pauseStartTime: freezed == pauseStartTime
          ? _value.pauseStartTime
          : pauseStartTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$GameStateImpl extends _GameState with DiagnosticableTreeMixin {
  const _$GameStateImpl(
      {required this.difficulty,
      required final List<List<int>> board,
      final List<List<int>> puzzle = const <List<int>>[],
      required final Map<String, List<int>> pencils,
      required final List<int> selected,
      required this.pencilMode,
      required this.mistakes,
      required this.maxMistakes,
      required this.won,
      required this.lost,
      required this.startTime,
      required this.hintsUsed,
      required final List<GameState> undoStack,
      required final List<GameState> redoStack,
      required this.autoCheckEnabled,
      required this.elapsedSeconds,
      required this.isPaused,
      required this.pauseStartTime})
      : _board = board,
        _puzzle = puzzle,
        _pencils = pencils,
        _selected = selected,
        _undoStack = undoStack,
        _redoStack = redoStack,
        super._();

  factory _$GameStateImpl.fromJson(Map<String, dynamic> json) =>
      _$$GameStateImplFromJson(json);

  @override
  final String difficulty;
  final List<List<int>> _board;
  @override
  List<List<int>> get board {
    if (_board is EqualUnmodifiableListView) return _board;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_board);
  }

  final List<List<int>> _puzzle;
  @override
  @JsonKey()
  List<List<int>> get puzzle {
    if (_puzzle is EqualUnmodifiableListView) return _puzzle;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_puzzle);
  }

  final Map<String, List<int>> _pencils;
  @override
  Map<String, List<int>> get pencils {
    if (_pencils is EqualUnmodifiableMapView) return _pencils;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_pencils);
  }

// Stored as "row,col": [marks]
  final List<int> _selected;
// Stored as "row,col": [marks]
  @override
  List<int> get selected {
    if (_selected is EqualUnmodifiableListView) return _selected;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_selected);
  }

// [row, col]
  @override
  final bool pencilMode;
  @override
  final int mistakes;
  @override
  final int maxMistakes;
  @override
  final bool won;
  @override
  final bool lost;
  @override
  final DateTime startTime;
  @override
  final int hintsUsed;
  final List<GameState> _undoStack;
  @override
  List<GameState> get undoStack {
    if (_undoStack is EqualUnmodifiableListView) return _undoStack;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_undoStack);
  }

  final List<GameState> _redoStack;
  @override
  List<GameState> get redoStack {
    if (_redoStack is EqualUnmodifiableListView) return _redoStack;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_redoStack);
  }

  @override
  final bool autoCheckEnabled;
  @override
  final int elapsedSeconds;
  @override
  final bool isPaused;
  @override
  final DateTime? pauseStartTime;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'GameState(difficulty: $difficulty, board: $board, puzzle: $puzzle, pencils: $pencils, selected: $selected, pencilMode: $pencilMode, mistakes: $mistakes, maxMistakes: $maxMistakes, won: $won, lost: $lost, startTime: $startTime, hintsUsed: $hintsUsed, undoStack: $undoStack, redoStack: $redoStack, autoCheckEnabled: $autoCheckEnabled, elapsedSeconds: $elapsedSeconds, isPaused: $isPaused, pauseStartTime: $pauseStartTime)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'GameState'))
      ..add(DiagnosticsProperty('difficulty', difficulty))
      ..add(DiagnosticsProperty('board', board))
      ..add(DiagnosticsProperty('puzzle', puzzle))
      ..add(DiagnosticsProperty('pencils', pencils))
      ..add(DiagnosticsProperty('selected', selected))
      ..add(DiagnosticsProperty('pencilMode', pencilMode))
      ..add(DiagnosticsProperty('mistakes', mistakes))
      ..add(DiagnosticsProperty('maxMistakes', maxMistakes))
      ..add(DiagnosticsProperty('won', won))
      ..add(DiagnosticsProperty('lost', lost))
      ..add(DiagnosticsProperty('startTime', startTime))
      ..add(DiagnosticsProperty('hintsUsed', hintsUsed))
      ..add(DiagnosticsProperty('undoStack', undoStack))
      ..add(DiagnosticsProperty('redoStack', redoStack))
      ..add(DiagnosticsProperty('autoCheckEnabled', autoCheckEnabled))
      ..add(DiagnosticsProperty('elapsedSeconds', elapsedSeconds))
      ..add(DiagnosticsProperty('isPaused', isPaused))
      ..add(DiagnosticsProperty('pauseStartTime', pauseStartTime));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GameStateImpl &&
            (identical(other.difficulty, difficulty) ||
                other.difficulty == difficulty) &&
            const DeepCollectionEquality().equals(other._board, _board) &&
            const DeepCollectionEquality().equals(other._puzzle, _puzzle) &&
            const DeepCollectionEquality().equals(other._pencils, _pencils) &&
            const DeepCollectionEquality().equals(other._selected, _selected) &&
            (identical(other.pencilMode, pencilMode) ||
                other.pencilMode == pencilMode) &&
            (identical(other.mistakes, mistakes) ||
                other.mistakes == mistakes) &&
            (identical(other.maxMistakes, maxMistakes) ||
                other.maxMistakes == maxMistakes) &&
            (identical(other.won, won) || other.won == won) &&
            (identical(other.lost, lost) || other.lost == lost) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.hintsUsed, hintsUsed) ||
                other.hintsUsed == hintsUsed) &&
            const DeepCollectionEquality()
                .equals(other._undoStack, _undoStack) &&
            const DeepCollectionEquality()
                .equals(other._redoStack, _redoStack) &&
            (identical(other.autoCheckEnabled, autoCheckEnabled) ||
                other.autoCheckEnabled == autoCheckEnabled) &&
            (identical(other.elapsedSeconds, elapsedSeconds) ||
                other.elapsedSeconds == elapsedSeconds) &&
            (identical(other.isPaused, isPaused) ||
                other.isPaused == isPaused) &&
            (identical(other.pauseStartTime, pauseStartTime) ||
                other.pauseStartTime == pauseStartTime));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      difficulty,
      const DeepCollectionEquality().hash(_board),
      const DeepCollectionEquality().hash(_puzzle),
      const DeepCollectionEquality().hash(_pencils),
      const DeepCollectionEquality().hash(_selected),
      pencilMode,
      mistakes,
      maxMistakes,
      won,
      lost,
      startTime,
      hintsUsed,
      const DeepCollectionEquality().hash(_undoStack),
      const DeepCollectionEquality().hash(_redoStack),
      autoCheckEnabled,
      elapsedSeconds,
      isPaused,
      pauseStartTime);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$GameStateImplCopyWith<_$GameStateImpl> get copyWith =>
      __$$GameStateImplCopyWithImpl<_$GameStateImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$GameStateImplToJson(
      this,
    );
  }
}

abstract class _GameState extends GameState {
  const factory _GameState(
      {required final String difficulty,
      required final List<List<int>> board,
      final List<List<int>> puzzle,
      required final Map<String, List<int>> pencils,
      required final List<int> selected,
      required final bool pencilMode,
      required final int mistakes,
      required final int maxMistakes,
      required final bool won,
      required final bool lost,
      required final DateTime startTime,
      required final int hintsUsed,
      required final List<GameState> undoStack,
      required final List<GameState> redoStack,
      required final bool autoCheckEnabled,
      required final int elapsedSeconds,
      required final bool isPaused,
      required final DateTime? pauseStartTime}) = _$GameStateImpl;
  const _GameState._() : super._();

  factory _GameState.fromJson(Map<String, dynamic> json) =
      _$GameStateImpl.fromJson;

  @override
  String get difficulty;
  @override
  List<List<int>> get board;
  @override
  List<List<int>> get puzzle;
  @override
  Map<String, List<int>> get pencils;
  @override // Stored as "row,col": [marks]
  List<int> get selected;
  @override // [row, col]
  bool get pencilMode;
  @override
  int get mistakes;
  @override
  int get maxMistakes;
  @override
  bool get won;
  @override
  bool get lost;
  @override
  DateTime get startTime;
  @override
  int get hintsUsed;
  @override
  List<GameState> get undoStack;
  @override
  List<GameState> get redoStack;
  @override
  bool get autoCheckEnabled;
  @override
  int get elapsedSeconds;
  @override
  bool get isPaused;
  @override
  DateTime? get pauseStartTime;
  @override
  @JsonKey(ignore: true)
  _$$GameStateImplCopyWith<_$GameStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
