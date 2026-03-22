import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/mixer_models.dart';
import '../services/mixer_audio_service.dart';
import 'mixer_state.dart';

/// Manages the ambient-sound Mixer state and audio playback.
class MixerCubit extends Cubit<MixerState> {
  final MixerAudioService _audioService;

  MixerCubit({required MixerAudioService audioService})
      : _audioService = audioService,
        super(MixerState(categories: defaultMixerVariants()));

  /// Select a sound category tab.
  void selectCategory(SoundCategory category) {
    emit(state.copyWith(selectedCategory: category));
  }

  /// Toggle master mute on/off.
  void toggleMasterMute() {
    final newMuted = !state.isMasterMuted;
    emit(state.copyWith(isMasterMuted: newMuted));

    if (newMuted) {
      _audioService.muteAll();
    } else {
      _audioService.unmuteAll();
    }
  }

  /// Update the volume of a specific variant and manage audio playback.
  void setVolume(String variantId, double volume) {
    final updated = <SoundCategory, List<SoundVariant>>{};

    String? assetPath;
    bool variantMuted = false;
    for (final entry in state.categories.entries) {
      updated[entry.key] = entry.value.map((v) {
        if (v.id == variantId) {
          assetPath = v.assetPath;
          variantMuted = v.isMuted;
          return v.copyWith(volume: volume);
        }
        return v;
      }).toList();
    }

    emit(state.copyWith(categories: updated));

    // Drive audio — only for variants that have a sound file and are not muted
    if (assetPath != null) {
      final effectiveVolume = variantMuted ? 0.0 : volume;
      _audioService.setVolume(variantId, assetPath!, effectiveVolume);
    }
  }

  /// Toggle mute on a single variant by tapping its icon.
  ///
  /// When muted, audio stops but the slider remembers its position.
  /// When unmuted, audio resumes at the remembered volume.
  void toggleVariantMute(String variantId) {
    final updated = <SoundCategory, List<SoundVariant>>{};

    String? assetPath;
    double effectiveVolume = 0;
    for (final entry in state.categories.entries) {
      updated[entry.key] = entry.value.map((v) {
        if (v.id == variantId) {
          assetPath = v.assetPath;
          final newMuted = !v.isMuted;
          effectiveVolume = newMuted ? 0 : v.volume;
          return v.copyWith(isMuted: newMuted);
        }
        return v;
      }).toList();
    }

    emit(state.copyWith(categories: updated));

    if (assetPath != null) {
      _audioService.setVolume(variantId, assetPath!, effectiveVolume);
    }
  }

  @override
  Future<void> close() async {
    await _audioService.stopAll();
    return super.close();
  }
}
