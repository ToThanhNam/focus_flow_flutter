import 'package:audioplayers/audioplayers.dart';

/// Lightweight service for playing timer alert sounds.
///
/// Uses [AudioPlayer] from the `audioplayers` package.
/// Sounds are bundled in `assets/sounds/`.
class TimerSoundService {
  static final TimerSoundService _instance = TimerSoundService._();
  factory TimerSoundService() => _instance;
  TimerSoundService._();

  AudioPlayer? _player;

  AudioPlayer get _audioPlayer {
    _player ??= AudioPlayer();
    return _player!;
  }

  /// Play the "focus session complete" alert — a clear, prominent sound.
  Future<void> playFocusEndSound() async {
    await _audioPlayer.stop();
    await _audioPlayer.setVolume(1.0);
    await _audioPlayer.play(AssetSource('sounds/task_complete.wav'));
  }

  /// Play the "break is over" alert — same sound at softer volume.
  Future<void> playBreakEndSound() async {
    await _audioPlayer.stop();
    await _audioPlayer.setVolume(0.7);
    await _audioPlayer.play(AssetSource('sounds/task_complete.wav'));
  }

  /// Release resources when no longer needed.
  Future<void> dispose() async {
    await _player?.dispose();
    _player = null;
  }
}
