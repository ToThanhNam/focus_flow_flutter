import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';
import 'package:focus_flow_flutter/features/journeys/domain/entities/create_journey_data.dart';
import 'package:focus_flow_flutter/features/journeys/presentation/widgets/journey_step_scaffold.dart';
import 'package:focus_flow_flutter/features/journeys/presentation/screens/create_journey_step2.dart';
import 'package:focus_flow_flutter/features/task_detail/presentation/widgets/due_date_picker_sheet.dart';

/// Step 1: Foundation — Journey title, start date, target date.
class CreateJourneyStep1 extends StatefulWidget {
  const CreateJourneyStep1({super.key});

  @override
  State<CreateJourneyStep1> createState() => _CreateJourneyStep1State();
}

class _CreateJourneyStep1State extends State<CreateJourneyStep1> {
  final _data = CreateJourneyData();
  final _titleController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _data.startDate : _data.targetDate;
    final picked = await DueDatePickerSheet.show(
      context,
      initialDate: initial,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _data.startDate = picked;
        } else {
          _data.targetDate = picked;
        }
      });
    }
  }

  void _goNext() {
    _data.title = _titleController.text.trim();
    if (_data.title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a journey title')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateJourneyStep2(data: _data),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return JourneyStepScaffold(
      currentStep: 1,
      title: 'Foundation',
      subtitle: 'Set the core parameters of your focus journey.',
      nextLabel: 'Next: Define Path',
      onNext: _goNext,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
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
              // Journey Title
              _buildLabel('JOURNEY TITLE'),
              const SizedBox(height: 8),
              _buildInputField(
                controller: _titleController,
                placeholder: 'e.g. Master Piano',
                icon: Icons.yard_rounded,
                iconColor: AppPalette.primary,
              ),
              const SizedBox(height: 24),

              // Start Date
              _buildLabel('START DATE'),
              const SizedBox(height: 8),
              _buildDateField(
                value: _data.startDate,
                placeholder: 'Select Start Date',
                icon: Icons.calendar_today,
                onTap: () => _pickDate(isStart: true),
              ),
              const SizedBox(height: 24),

              // Target Date
              _buildLabel('TARGET DATE'),
              const SizedBox(height: 8),
              _buildDateField(
                value: _data.targetDate,
                placeholder: 'Select Target Date',
                icon: Icons.event,
                onTap: () => _pickDate(isStart: false),
              ),

              // Duration sub-text
              if (_data.startDate != null && _data.targetDate != null)
                _buildDurationText(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDurationText() {
    final start = _data.startDate!;
    final target = _data.targetDate!;
    final totalDays = target.difference(start).inDays;

    if (totalDays <= 0) {
      return Padding(
        padding: const EdgeInsets.only(top: 8, left: 4),
        child: Text(
          'Target date must be after start date',
          style: GoogleFonts.inter(
            fontSize: 12,
            color: const Color(0xFFEF4444),
          ),
        ),
      );
    }

    final months = totalDays ~/ 30;
    final remainingDays = totalDays % 30;
    final parts = <String>[];
    if (months > 0) parts.add('$months month${months > 1 ? 's' : ''}');
    if (remainingDays > 0) parts.add('$remainingDays day${remainingDays > 1 ? 's' : ''}');
    final periodText = parts.join(', ');

    return Padding(
      padding: const EdgeInsets.only(top: 10, left: 4),
      child: Row(
        children: [
          Icon(Icons.timelapse_rounded, size: 16, color: AppPalette.primary),
          const SizedBox(width: 6),
          Text(
            '$totalDays days — $periodText',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppPalette.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF94A3B8),
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String placeholder,
    required IconData icon,
    Color iconColor = const Color(0xFF94A3B8),
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8F7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        autofocus: false,
        style: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF0F172A),
        ),
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: GoogleFonts.inter(
            fontSize: 15,
            color: const Color(0xFF94A3B8),
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 16, right: 12),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppPalette.primary,
              width: 1.5,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildDateField({
    required DateTime? value,
    required String placeholder,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final display = value != null
        ? DateFormat('MMM d, yyyy').format(value)
        : placeholder;
    final hasValue = value != null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF6F8F7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: const Color(0xFF94A3B8)),
            const SizedBox(width: 12),
            Text(
              display,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: hasValue ? FontWeight.w500 : FontWeight.w400,
                color: hasValue
                    ? const Color(0xFF0F172A)
                    : const Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
