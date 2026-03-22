import 'package:equatable/equatable.dart';

import '../../domain/entities/mixer_models.dart';

class MixerState extends Equatable {
  /// Currently selected sound category tab.
  final SoundCategory selectedCategory;

  /// Whether all sound is muted.
  final bool isMasterMuted;

  /// Variants per category with their volume levels.
  final Map<SoundCategory, List<SoundVariant>> categories;

  const MixerState({
    this.selectedCategory = SoundCategory.rain,
    this.isMasterMuted = false,
    this.categories = const {},
  });

  /// Convenience getter for the variants of the selected category.
  List<SoundVariant> get currentVariants =>
      categories[selectedCategory] ?? const [];

  MixerState copyWith({
    SoundCategory? selectedCategory,
    bool? isMasterMuted,
    Map<SoundCategory, List<SoundVariant>>? categories,
  }) {
    return MixerState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      isMasterMuted: isMasterMuted ?? this.isMasterMuted,
      categories: categories ?? this.categories,
    );
  }

  @override
  List<Object?> get props => [selectedCategory, isMasterMuted, categories];
}
