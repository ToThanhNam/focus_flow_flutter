import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

/// Manages ambient-sound playback for the Mixer.
///
/// Each active sound variant uses **two** [AudioPlayer] instances (A and B)
/// that crossfade near the loop point, producing a seamless infinite loop
/// with no audible gap or click.
///
/// Only variants with `volume > 0` allocate players — memory-efficient.
class MixerAudioService {
  /// Duration of the crossfade overlap in seconds.
  static const double _crossfadeSec = 3.0;

  /// How often the crossfade ticker runs (ms).
  static const int _tickMs = 50;

  /// Active looping tracks keyed by variant ID.
  final Map<String, _LoopingTrack> _tracks = {};

  bool _isMuted = false;

  // ─── Public API ────────────────────────────────────────────

  /// Start or update playback for a variant.
  ///
  /// If `volume > 0` and no track exists, creates one and starts playing.
  /// If `volume > 0` and track exists, updates its volume.
  /// If `volume == 0`, stops and disposes the track.
  Future<void> setVolume(String variantId, String assetPath, double volume) async {
    if (volume <= 0) {
      await stop(variantId);
      return;
    }

    final existing = _tracks[variantId];
    if (existing != null) {
      existing.targetVolume = volume;
      if (!_isMuted) {
        await existing.activePlayer.setVolume(volume);
      }
      return;
    }

    // Create a new track
    await _startTrack(variantId, assetPath, volume);
  }

  /// Stop and dispose a single variant.
  Future<void> stop(String variantId) async {
    final track = _tracks.remove(variantId);
    if (track != null) {
      await track.dispose();
    }
  }

  /// Mute all active tracks — pause playback, keep positions.
  Future<void> muteAll() async {
    _isMuted = true;
    for (final track in _tracks.values) {
      await track.playerA.pause();
      await track.playerB.pause();
    }
  }

  /// Unmute all tracks — resume from paused positions.
  Future<void> unmuteAll() async {
    _isMuted = false;
    for (final track in _tracks.values) {
      // Only resume the players that were actually playing
      if (track.isAActive) {
        await track.playerA.setVolume(track.targetVolume);
        await track.playerA.resume();
        // B might be mid-crossfade
        if (track.playerB.state == PlayerState.paused) {
          await track.playerB.resume();
        }
      } else {
        await track.playerB.setVolume(track.targetVolume);
        await track.playerB.resume();
        if (track.playerA.state == PlayerState.paused) {
          await track.playerA.resume();
        }
      }
    }
  }

  /// Stop all tracks and dispose everything.
  Future<void> stopAll() async {
    for (final track in _tracks.values) {
      await track.dispose();
    }
    _tracks.clear();
    _isMuted = false;
  }

  /// Full cleanup.
  Future<void> dispose() async {
    await stopAll();
  }

  // ─── Internal ──────────────────────────────────────────────

  Future<void> _startTrack(
      String variantId, String assetPath, double volume) async {
    final track = _LoopingTrack(
      variantId: variantId,
      assetPath: assetPath,
      targetVolume: volume,
    );
    _tracks[variantId] = track;

    // Get the duration of the clip
    await track.playerA.setSource(AssetSource(assetPath));
    // audioplayers sometimes needs a moment to determine duration
    Duration? dur = await track.playerA.getDuration();
    if (dur == null || dur.inMilliseconds == 0) {
      // Fallback: wait briefly and retry
      await Future.delayed(const Duration(milliseconds: 300));
      dur = await track.playerA.getDuration();
    }
    track.totalDuration = dur ?? const Duration(seconds: 30);

    // Start playing
    await track.playerA.setVolume(_isMuted ? 0.0 : volume);
    await track.playerA.play(AssetSource(assetPath));
    track.isAActive = true;

    // Set up position monitoring for crossfade
    _setupPositionListener(track);
  }

  void _setupPositionListener(_LoopingTrack track) {
    // Listen to position of the active player
    track.positionSub?.cancel();

    final activePlayer = track.isAActive ? track.playerA : track.playerB;

    track.positionSub = activePlayer.onPositionChanged.listen((position) {
      if (track.isCrossfading || track.isDisposed) return;

      final remainingSec =
          (track.totalDuration.inMilliseconds - position.inMilliseconds) /
              1000.0;

      if (remainingSec <= _crossfadeSec && remainingSec > 0) {
        _beginCrossfade(track);
      }
    });

    // Also listen for completion (safety net)
    track.completeSub?.cancel();
    track.completeSub = activePlayer.onPlayerComplete.listen((_) {
      if (track.isDisposed) return;
      // Active player finished — swap and restart monitoring
      _onPlayerComplete(track);
    });
  }

  void _beginCrossfade(_LoopingTrack track) {
    if (track.isCrossfading || track.isDisposed) return;
    track.isCrossfading = true;

    final outgoing = track.isAActive ? track.playerA : track.playerB;
    final incoming = track.isAActive ? track.playerB : track.playerA;

    // Start the incoming player from the beginning at volume 0
    incoming.setVolume(0.0);
    incoming.play(AssetSource(track.assetPath));

    // Crossfade via periodic timer
    final totalTicks = (_crossfadeSec * 1000 / _tickMs).round();
    int tick = 0;

    track.crossfadeTimer?.cancel();
    track.crossfadeTimer = Timer.periodic(
      Duration(milliseconds: _tickMs),
      (timer) {
        if (track.isDisposed) {
          timer.cancel();
          return;
        }

        tick++;
        final progress = (tick / totalTicks).clamp(0.0, 1.0);
        final vol = _isMuted ? 0.0 : track.targetVolume;

        outgoing.setVolume(vol * (1.0 - progress));
        incoming.setVolume(vol * progress);

        if (progress >= 1.0) {
          timer.cancel();
          outgoing.stop();

          // Swap roles
          track.isAActive = !track.isAActive;
          track.isCrossfading = false;

          // Re-setup position listener on the now-active player
          _setupPositionListener(track);
        }
      },
    );
  }

  void _onPlayerComplete(_LoopingTrack track) {
    if (track.isDisposed) return;

    if (!track.isCrossfading) {
      // Player finished without crossfade (e.g. very short clip)
      // Start the other player from the beginning
      final next = track.isAActive ? track.playerB : track.playerA;
      next.setVolume(_isMuted ? 0.0 : track.targetVolume);
      next.play(AssetSource(track.assetPath));
      track.isAActive = !track.isAActive;
      _setupPositionListener(track);
    }
  }
}

/// Internal model for a single looping sound track.
class _LoopingTrack {
  final String variantId;
  final String assetPath;
  final AudioPlayer playerA = AudioPlayer();
  final AudioPlayer playerB = AudioPlayer();
  bool isAActive = true;
  bool isCrossfading = false;
  bool isDisposed = false;
  double targetVolume;
  Duration totalDuration = Duration.zero;
  Timer? crossfadeTimer;
  StreamSubscription? positionSub;
  StreamSubscription? completeSub;

  _LoopingTrack({
    required this.variantId,
    required this.assetPath,
    required this.targetVolume,
  });

  AudioPlayer get activePlayer => isAActive ? playerA : playerB;

  Future<void> dispose() async {
    isDisposed = true;
    crossfadeTimer?.cancel();
    positionSub?.cancel();
    completeSub?.cancel();
    await playerA.stop();
    await playerB.stop();
    await playerA.dispose();
    await playerB.dispose();
  }
}
