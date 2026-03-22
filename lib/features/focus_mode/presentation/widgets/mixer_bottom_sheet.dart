import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/mixer_models.dart';
import '../cubit/mixer_cubit.dart';
import '../cubit/mixer_state.dart';

/// Bottom sheet that displays the ambient-sound Mixer.
///
/// Provides category selection and per-variant volume sliders.
/// UI-only for now — no actual audio playback.
class MixerBottomSheet extends StatelessWidget {
  const MixerBottomSheet({super.key});

  static const _brandGreen = Color(0xFF2EBD6F);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MixerCubit, MixerState>(
      builder: (context, state) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A).withValues(alpha: 0.92),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: 0.15),
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 40,
                offset: const Offset(0, -10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDragHandle(),
              _buildHeader(context, state),
              const SizedBox(height: 16),
              _buildCategoryRow(context, state),
              const SizedBox(height: 20),
              Flexible(
                child: _buildVariantSliders(context, state),
              ),
              SizedBox(
                  height: MediaQuery.of(context).padding.bottom + 16),
            ],
          ),
        );
      },
    );
  }

  // ─── Drag Handle ───────────────────────────────────────────
  Widget _buildDragHandle() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Container(
        width: 48,
        height: 5,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }

  // ─── Header: "Mixer" + Master Mute ─────────────────────────
  Widget _buildHeader(BuildContext context, MixerState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          const Text(
            'Mixer',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const Spacer(),
          Text(
            'MASTER MUTE',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 28,
            width: 44,
            child: FittedBox(
              fit: BoxFit.cover,
              child: Switch(
                value: state.isMasterMuted,
                onChanged: (_) =>
                    context.read<MixerCubit>().toggleMasterMute(),
                activeColor: _brandGreen,
                activeTrackColor: _brandGreen.withValues(alpha: 0.4),
                inactiveThumbColor: Colors.white70,
                inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
                trackOutlineColor:
                    WidgetStateProperty.all(Colors.transparent),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Category row (horizontally scrollable) ────────────────
  Widget _buildCategoryRow(BuildContext context, MixerState state) {
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: SoundCategory.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (_, index) {
          final category = SoundCategory.values[index];
          final isSelected = state.selectedCategory == category;
          return _buildCategoryButton(context, category, isSelected);
        },
      ),
    );
  }

  Widget _buildCategoryButton(
      BuildContext context, SoundCategory category, bool isSelected) {
    return GestureDetector(
      onTap: () => context.read<MixerCubit>().selectCategory(category),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Neumorphic icon button
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.transparent
                  : const Color(0xFF1E293B).withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? _brandGreen
                    : Colors.white.withValues(alpha: 0.05),
                width: 1,
              ),
              boxShadow: isSelected
                  ? [
                      // Inset-like shadows for pressed state
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 6,
                        offset: const Offset(3, 3),
                      ),
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.05),
                        blurRadius: 2,
                        offset: const Offset(-1, -1),
                      ),
                      BoxShadow(
                        color: _brandGreen.withValues(alpha: 0.2),
                        blurRadius: 8,
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(5, 5),
                      ),
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.05),
                        blurRadius: 5,
                        offset: const Offset(-2, -2),
                      ),
                    ],
            ),
            child: Center(
              child: Icon(
                category.icon,
                size: 24,
                color: isSelected
                    ? _brandGreen
                    : Colors.white.withValues(alpha: 0.6),
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Label
          Text(
            category.label,
            style: TextStyle(
              color: isSelected
                  ? Colors.white.withValues(alpha: 0.9)
                  : Colors.white.withValues(alpha: 0.5),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Variant sliders ───────────────────────────────────────
  Widget _buildVariantSliders(BuildContext context, MixerState state) {
    final variants = state.currentVariants;

    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: variants.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, index) {
        return _buildSliderCard(context, variants[index], state.isMasterMuted);
      },
    );
  }

  Widget _buildSliderCard(
      BuildContext context, SoundVariant variant, bool isMuted) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(4, 4),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(-2, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Tappable icon to toggle mute
          GestureDetector(
            onTap: () => context
                .read<MixerCubit>()
                .toggleVariantMute(variant.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: variant.isMuted
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                variant.isMuted
                    ? Icons.volume_off_rounded
                    : variant.icon,
                size: 22,
                color: variant.isMuted
                    ? Colors.white.withValues(alpha: 0.25)
                    : (variant.volume > 0 && !isMuted
                        ? Colors.white.withValues(alpha: 0.8)
                        : Colors.white.withValues(alpha: 0.4)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                activeTrackColor: (isMuted || variant.isMuted)
                    ? Colors.white.withValues(alpha: 0.15)
                    : _brandGreen.withValues(alpha: 0.6),
                inactiveTrackColor:
                    Colors.white.withValues(alpha: 0.1),
                thumbColor: (isMuted || variant.isMuted)
                    ? Colors.white54
                    : const Color(0xFFE2E8F0),
                thumbShape: _MixerThumbShape(
                  borderColor: (isMuted || variant.isMuted)
                      ? Colors.white24
                      : _brandGreen,
                ),
                trackHeight: 6,
                overlayColor: _brandGreen.withValues(alpha: 0.1),
                trackShape: const RoundedRectSliderTrackShape(),
              ),
              child: Slider(
                value: variant.volume,
                onChanged: (value) => context
                    .read<MixerCubit>()
                    .setVolume(variant.id, value),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom thumb with a green border ring, matching the Stitch design.
class _MixerThumbShape extends SliderComponentShape {
  final Color borderColor;
  const _MixerThumbShape({required this.borderColor});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size(20, 20);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;

    // Shadow
    canvas.drawCircle(
      center + const Offset(1, 2),
      10,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    // Fill
    canvas.drawCircle(
      center,
      9,
      Paint()..color = sliderTheme.thumbColor ?? const Color(0xFFE2E8F0),
    );

    // Border ring
    canvas.drawCircle(
      center,
      9,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }
}
