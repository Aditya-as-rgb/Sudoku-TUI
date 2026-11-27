// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$GameStateImpl _$$GameStateImplFromJson(Map<String, dynamic> json) =>
    _$GameStateImpl(
      difficulty: json['difficulty'] as String,
      board: (json['board'] as List<dynamic>)
          .map((e) =>
              (e as List<dynamic>).map((e) => (e as num).toInt()).toList())
          .toList(),
      puzzle: (json['puzzle'] as List<dynamic>?)
              ?.map((e) =>
                  (e as List<dynamic>).map((e) => (e as num).toInt()).toList())
              .toList() ??
          const <List<int>>[],
      pencils: (json['pencils'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(
            k, (e as List<dynamic>).map((e) => (e as num).toInt()).toList()),
      ),
      selected: (json['selected'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      pencilMode: json['pencilMode'] as bool,
      mistakes: (json['mistakes'] as num).toInt(),
      maxMistakes: (json['maxMistakes'] as num).toInt(),
      won: json['won'] as bool,
      lost: json['lost'] as bool,
      startTime: DateTime.parse(json['startTime'] as String),
      hintsUsed: (json['hintsUsed'] as num).toInt(),
      undoStack: (json['undoStack'] as List<dynamic>)
          .map((e) => GameState.fromJson(e as Map<String, dynamic>))
          .toList(),
      redoStack: (json['redoStack'] as List<dynamic>)
          .map((e) => GameState.fromJson(e as Map<String, dynamic>))
          .toList(),
      autoCheckEnabled: json['autoCheckEnabled'] as bool,
      elapsedSeconds: (json['elapsedSeconds'] as num).toInt(),
      isPaused: json['isPaused'] as bool,
      pauseStartTime: json['pauseStartTime'] == null
          ? null
          : DateTime.parse(json['pauseStartTime'] as String),
    );

Map<String, dynamic> _$$GameStateImplToJson(_$GameStateImpl instance) =>
    <String, dynamic>{
      'difficulty': instance.difficulty,
      'board': instance.board,
      'puzzle': instance.puzzle,
      'pencils': instance.pencils,
      'selected': instance.selected,
      'pencilMode': instance.pencilMode,
      'mistakes': instance.mistakes,
      'maxMistakes': instance.maxMistakes,
      'won': instance.won,
      'lost': instance.lost,
      'startTime': instance.startTime.toIso8601String(),
      'hintsUsed': instance.hintsUsed,
      'undoStack': instance.undoStack,
      'redoStack': instance.redoStack,
      'autoCheckEnabled': instance.autoCheckEnabled,
      'elapsedSeconds': instance.elapsedSeconds,
      'isPaused': instance.isPaused,
      'pauseStartTime': instance.pauseStartTime?.toIso8601String(),
    };
