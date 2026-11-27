import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';

class AudioService {
  AudioPlayer? _player;
  Future<void> _playback = Future.value();

  Future<void> playMoveSound() async {
    await _tryPlay('sounds/move.wav');
  }

  Future<void> playErrorSound() async {
    await _tryPlay('sounds/error.wav');
  }

  Future<void> playWinSound() async {
    await _tryPlay('sounds/win.wav');
  }

  Future<void> playHintSound() async {
    await _tryPlay('sounds/hint.wav');
  }

  Future<void> playPencilSound() async {
    await _tryPlay('sounds/pencil.wav');
  }

  Future<void> playUndoSound() async {
    await _tryPlay('sounds/undo.wav');
  }

  Future<void> _tryPlay(String asset) {
    _playback = _playback.then((_) async {
      try {
        final player = _player ??= AudioPlayer();
        await player.stop();
        await player.play(AssetSource(asset));
      } catch (error) {
        debugPrint('Sudoku sound playback failed: $error');
      }
    });
    return _playback;
  }

  Future<void> dispose() async {
    await _playback;
    await _player?.dispose();
  }
}

class HapticService {
  bool _vibrationSupported = false;
  bool _checked = false;

  Future<void> _checkSupport() async {
    if (_checked) return;
    try {
      _vibrationSupported = await Vibration.hasVibrator();
    } catch (e) {
      _vibrationSupported = false;
    }
    _checked = true;
  }

  Future<void> lightImpact() async {
    await _checkSupport();
    if (!_vibrationSupported) return;
    try {
      await Vibration.vibrate(duration: 10);
    } catch (e) {
      // Ignore vibration errors
    }
  }

  Future<void> mediumImpact() async {
    await _checkSupport();
    if (!_vibrationSupported) return;
    try {
      await Vibration.vibrate(duration: 20);
    } catch (e) {
      // Ignore vibration errors
    }
  }

  Future<void> heavyImpact() async {
    await _checkSupport();
    if (!_vibrationSupported) return;
    try {
      await Vibration.vibrate(duration: 40);
    } catch (e) {
      // Ignore vibration errors
    }
  }

  Future<void> successFeedback() async {
    await _checkSupport();
    if (!_vibrationSupported) return;
    try {
      await Vibration.vibrate(pattern: [0, 10, 50, 10]);
    } catch (e) {
      // Ignore vibration errors
    }
  }

  Future<void> errorFeedback() async {
    await _checkSupport();
    if (!_vibrationSupported) return;
    try {
      await Vibration.vibrate(pattern: [0, 50, 50, 50]);
    } catch (e) {
      // Ignore vibration errors
    }
  }

  Future<void> winFeedback() async {
    await _checkSupport();
    if (!_vibrationSupported) return;
    try {
      await Vibration.vibrate(pattern: [0, 10, 50, 10, 50, 10, 100]);
    } catch (e) {
      // Ignore vibration errors
    }
  }
}
