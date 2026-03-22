import 'package:flutter/material.dart';

/// Sound categories available in the Mixer.
enum SoundCategory {
  rain(icon: Icons.water_drop, label: 'Rain'),
  wind(icon: Icons.air, label: 'Wind'),
  forest(icon: Icons.forest, label: 'Forest'),
  waves(icon: Icons.waves, label: 'Waves'),
  noise(icon: Icons.graphic_eq, label: 'Noise'),
  lofi(icon: Icons.headphones, label: 'Lofi');

  final IconData icon;
  final String label;
  const SoundCategory({required this.icon, required this.label});
}

/// A single sound variant within a category (e.g. "Light Rain" under Rain).
class SoundVariant {
  final String id;
  final String label;
  final IconData icon;
  final double volume; // 0.0 – 1.0
  final bool isMuted;

  /// Asset path relative to `assets/`, e.g. `"sounds/mixer/rain_light.mp3"`.
  /// `null` means no audio file is available yet.
  final String? assetPath;

  const SoundVariant({
    required this.id,
    required this.label,
    required this.icon,
    this.volume = 0.0,
    this.isMuted = false,
    this.assetPath,
  });

  SoundVariant copyWith({double? volume, bool? isMuted}) {
    return SoundVariant(
      id: id,
      label: label,
      icon: icon,
      volume: volume ?? this.volume,
      isMuted: isMuted ?? this.isMuted,
      assetPath: assetPath,
    );
  }
}

/// Default variants per category.
Map<SoundCategory, List<SoundVariant>> defaultMixerVariants() {
  return {
    SoundCategory.rain: [
      const SoundVariant(
        id: 'rain_light',
        label: 'Light Rain',
        icon: Icons.grain,
        assetPath: 'sounds/mixer/rain_light.mp3',
      ),
      const SoundVariant(
        id: 'rain_thunder',
        label: 'Thunder',
        icon: Icons.thunderstorm,
        assetPath: 'sounds/mixer/rain_thunder.mp3',
      ),
      const SoundVariant(
        id: 'rain_roof',
        label: 'On Roof',
        icon: Icons.roofing,
        assetPath: 'sounds/mixer/rain_roof.mp3',
      ),
    ],
    SoundCategory.wind: [
      const SoundVariant(
          id: 'wind_gentle', label: 'Gentle', icon: Icons.air),
      const SoundVariant(
          id: 'wind_strong', label: 'Strong', icon: Icons.storm),
      const SoundVariant(
          id: 'wind_leaves', label: 'Leaves', icon: Icons.eco),
    ],
    SoundCategory.forest: [
      const SoundVariant(
          id: 'forest_ambient',
          label: 'Forest',
          icon: Icons.forest,
          assetPath: 'sounds/mixer/forest_ambient.mp3'),
      const SoundVariant(
          id: 'forest_birds',
          label: 'Birds',
          icon: Icons.flutter_dash,
          assetPath: 'sounds/mixer/forest_birds.mp3'),
      const SoundVariant(
          id: 'forest_fire',
          label: 'Campfire',
          icon: Icons.local_fire_department,
          assetPath: 'sounds/mixer/forest_fire.mp3'),
    ],
    SoundCategory.waves: [
      const SoundVariant(
          id: 'waves_ocean', label: 'Ocean', icon: Icons.waves),
      const SoundVariant(
          id: 'waves_shore', label: 'Shore', icon: Icons.beach_access),
      const SoundVariant(
          id: 'waves_deep', label: 'Deep Sea', icon: Icons.water),
    ],
    SoundCategory.noise: [
      const SoundVariant(
          id: 'noise_people',
          label: 'People',
          icon: Icons.groups_rounded,
          assetPath: 'sounds/mixer/noise_people.mp3'),
      const SoundVariant(
          id: 'noise_phone',
          label: 'Phone Ring',
          icon: Icons.phone_in_talk_rounded,
          assetPath: 'sounds/mixer/noise_phone.mp3'),
      const SoundVariant(
          id: 'noise_typing',
          label: 'Typing',
          icon: Icons.keyboard_rounded,
          assetPath: 'sounds/mixer/noise_typing.mp3'),
    ],
    SoundCategory.lofi: [
      const SoundVariant(
          id: 'lofi_music', label: 'Lofi Music', icon: Icons.music_note),
    ],
  };
}

