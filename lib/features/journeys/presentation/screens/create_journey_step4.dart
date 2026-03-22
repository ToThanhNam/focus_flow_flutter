import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';
import 'package:focus_flow_flutter/features/journeys/domain/entities/create_journey_data.dart';
import 'package:focus_flow_flutter/features/journeys/presentation/widgets/journey_step_scaffold.dart';

/// Step 4: Confirmation — review all journey details before planting.
class CreateJourneyStep4 extends StatelessWidget {
  final CreateJourneyData data;
  const CreateJourneyStep4({super.key, required this.data});

  void _plant(BuildContext context) {
    // Pop all the way back to Journeys list
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return JourneyStepScaffold(
      currentStep: 4,
      title: 'Review & Plant',
      subtitle: 'Everything looks good? Let\'s plant your seed!',
      nextLabel: 'Plant Your Seed!',
      nextIcon: Icons.yard_rounded,
      onNext: () => _plant(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF1F5F9)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildRow(
                icon: Icons.yard_rounded,
                label: 'Journey',
                value: data.title.isNotEmpty ? data.title : '—',
              ),
              _divider(),
              _buildRow(
                icon: Icons.calendar_today,
                label: 'Start',
                value: data.startDate != null
                    ? DateFormat('MMM d, yyyy').format(data.startDate!)
                    : 'Not set',
              ),
              _divider(),
              _buildRow(
                icon: Icons.event,
                label: 'Target',
                value: data.targetDate != null
                    ? DateFormat('MMM d, yyyy').format(data.targetDate!)
                    : 'Not set',
              ),
              _divider(),
              _buildColorRow(),
              _divider(),
              _buildRow(
                icon: Icons.list_alt,
                label: 'Tasks',
                value: '${data.tasks.length} scheduled',
              ),

              if (data.tasks.isNotEmpty) ...[
                const SizedBox(height: 16),
                ...data.tasks.take(10).map(_buildTaskItem),
                if (data.tasks.length > 10)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, left: 36),
                    child: Text(
                      '+${data.tasks.length - 10} more...',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF94A3B8)),
          const SizedBox(width: 12),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF64748B),
            ),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F172A),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.palette, size: 20, color: Color(0xFF94A3B8)),
          const SizedBox(width: 12),
          Text(
            'Color',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF64748B),
            ),
          ),
          const Spacer(),
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: data.accentColor,
              boxShadow: [
                BoxShadow(
                  color: data.accentColor.withOpacity(0.3),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskItem(JourneyTask task) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const SizedBox(width: 32),
          Icon(Icons.check_circle, size: 18, color: AppPalette.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              task.name,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF334155),
              ),
            ),
          ),
          if (task.displayLabel.isNotEmpty)
            Text(
              task.displayLabel,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: const Color(0xFF94A3B8),
              ),
            ),
        ],
      ),
    );
  }

  Widget _divider() {
    return const Divider(height: 1, color: Color(0xFFF1F5F9));
  }
}
