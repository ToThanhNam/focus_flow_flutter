import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';
import 'package:focus_flow_flutter/features/journeys/domain/entities/create_journey_data.dart';
import 'package:focus_flow_flutter/features/journeys/presentation/widgets/journey_step_scaffold.dart';
import 'package:focus_flow_flutter/features/journeys/presentation/screens/create_journey_step4.dart';

/// Step 3: Choose Color — palette picker with live journey card preview.
class CreateJourneyStep3 extends StatefulWidget {
  final CreateJourneyData data;
  const CreateJourneyStep3({super.key, required this.data});

  @override
  State<CreateJourneyStep3> createState() => _CreateJourneyStep3State();
}

class _CreateJourneyStep3State extends State<CreateJourneyStep3> {
  static const _palette = <_PaletteColor>[
    _PaletteColor('Emerald', Color(0xFF2DBE67)),
    _PaletteColor('Indigo', Color(0xFF818CF8)),
    _PaletteColor('Sky', Color(0xFF38BDF8)),
    _PaletteColor('Rose', Color(0xFFFB7185)),
    _PaletteColor('Amber', Color(0xFFFBBF24)),
    _PaletteColor('Teal', Color(0xFF2DD4BF)),
    _PaletteColor('Purple', Color(0xFFA78BFA)),
    _PaletteColor('Orange', Color(0xFFFB923C)),
    _PaletteColor('Cyan', Color(0xFF22D3EE)),
    _PaletteColor('Slate', Color(0xFF64748B)),
  ];

  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = _palette.indexWhere(
      (p) => p.color.value == widget.data.accentColor.value,
    );
    if (_selectedIndex < 0) _selectedIndex = 0;
  }

  void _selectColor(int index) {
    setState(() {
      _selectedIndex = index;
      widget.data.accentColor = _palette[index].color;
    });
  }

  void _goNext() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateJourneyStep4(data: widget.data),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = _palette[_selectedIndex];
    return JourneyStepScaffold(
      currentStep: 3,
      title: 'Choose Color',
      subtitle: 'Pick a color palette for your journey card.',
      nextLabel: 'Next: Confirm',
      onNext: _goNext,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Palette grid
            _buildPaletteGrid(),
            const SizedBox(height: 12),
            Center(
              child: Text(
                selected.name,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: selected.color,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Preview label
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                'PREVIEW',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF94A3B8),
                  letterSpacing: 2,
                ),
              ),
            ),

            // Live preview card
            _buildPreviewCard(selected.color),
          ],
        ),
      ),
    );
  }

  Widget _buildPaletteGrid() {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      alignment: WrapAlignment.center,
      children: List.generate(_palette.length, (i) {
        final isSelected = i == _selectedIndex;
        return GestureDetector(
          onTap: () => _selectColor(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _palette[i].color,
              border: isSelected
                  ? Border.all(color: Colors.white, width: 3)
                  : null,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: _palette[i].color.withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: _palette[i].color.withOpacity(0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: isSelected
                ? const Icon(Icons.check, color: Colors.white, size: 24)
                : null,
          ),
        );
      }),
    );
  }

  Widget _buildPreviewCard(Color accent) {
    final title = widget.data.title.isNotEmpty
        ? widget.data.title
        : 'Your Journey';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: accent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          // Progress circle
          SizedBox(
            width: 60,
            height: 60,
            child: CustomPaint(
              painter: _PreviewProgressPainter(color: accent),
              child: Center(
                child: Text(
                  '0%',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF334155),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 12, color: accent),
                    const SizedBox(width: 6),
                    Text(
                      '${widget.data.tasks.length} tasks planned',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                ),
              ],
            ),
            child: const Icon(
              Icons.chevron_right,
              color: Color(0xFF94A3B8),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaletteColor {
  final String name;
  final Color color;
  const _PaletteColor(this.name, this.color);
}

class _PreviewProgressPainter extends CustomPainter {
  final Color color;
  _PreviewProgressPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - 5) / 2;

    final bgPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius, bgPaint);

    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      0.15 * 2 * math.pi, // small preview arc
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PreviewProgressPainter old) =>
      old.color != color;
}
