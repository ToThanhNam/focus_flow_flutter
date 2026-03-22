import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/distraction_item.dart';
import '../cubit/focus_timer_cubit.dart';
import '../cubit/focus_timer_state.dart';

/// Bottom sheet that displays the "Distraction Parking Lot".
///
/// Shows existing distractions and lets the user add new ones inline.
class DistractionParkingLotSheet extends StatefulWidget {
  const DistractionParkingLotSheet({super.key});

  @override
  State<DistractionParkingLotSheet> createState() =>
      _DistractionParkingLotSheetState();
}

class _DistractionParkingLotSheetState
    extends State<DistractionParkingLotSheet> {
  bool _isAdding = false;
  final _textController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startAdding() {
    setState(() => _isAdding = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void _submitDistraction() {
    final text = _textController.text.trim();
    if (text.isNotEmpty) {
      context.read<FocusTimerCubit>().addDistraction(text);
    }
    _textController.clear();
    setState(() => _isAdding = false);
  }

  void _cancelAdding() {
    _textController.clear();
    setState(() => _isAdding = false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FocusTimerCubit, FocusTimerState>(
      builder: (context, state) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1F2E).withValues(alpha: 0.95),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Drag handle ──
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),

              // ── Header ──
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.sticky_note_2_outlined,
                      color: Colors.white.withValues(alpha: 0.7),
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Distraction Parking Lot',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          Icons.close,
                          color: Colors.white.withValues(alpha: 0.7),
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Divider ──
              Container(
                height: 1,
                color: Colors.white.withValues(alpha: 0.05),
              ),

              // ── List + Add ──
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: [
                    // Existing items
                    ...state.distractions.map(
                      (item) => _buildDistractionItem(context, item),
                    ),

                    // Add button / inline input
                    const SizedBox(height: 16),
                    _isAdding
                        ? _buildInlineInput()
                        : _buildAddButton(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ─── Item row ──────────────────────────────────────────────
  Widget _buildDistractionItem(
      BuildContext context, DistractionItem item) {
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) =>
          context.read<FocusTimerCubit>().removeDistraction(item.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Icon(Icons.delete_outline,
            color: Colors.redAccent.withValues(alpha: 0.8), size: 20),
      ),
      child: GestureDetector(
        onTap: () =>
            context.read<FocusTimerCubit>().toggleDistraction(item.id),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          margin: const EdgeInsets.only(bottom: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              // Circle checkbox
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: item.isDone
                        ? Colors.white.withValues(alpha: 0.4)
                        : Colors.white.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                  color: item.isDone
                      ? Colors.white.withValues(alpha: 0.15)
                      : Colors.transparent,
                ),
                child: item.isDone
                    ? Icon(Icons.check,
                        size: 12,
                        color: Colors.white.withValues(alpha: 0.6))
                    : null,
              ),
              const SizedBox(width: 12),
              // Text
              Expanded(
                child: Text(
                  item.text,
                  style: TextStyle(
                    color: item.isDone
                        ? Colors.white.withValues(alpha: 0.4)
                        : Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w300,
                    decoration: item.isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    decorationColor: Colors.white.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Add button (dashed border) ────────────────────────────
  Widget _buildAddButton() {
    return GestureDetector(
      onTap: _startAdding,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.add,
                size: 20, color: Colors.white.withValues(alpha: 0.6)),
            const SizedBox(width: 12),
            Text(
              'Add a new distraction',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
                fontWeight: FontWeight.w300,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Inline text field ─────────────────────────────────────
  Widget _buildInlineInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withValues(alpha: 0.08),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              focusNode: _focusNode,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w300,
              ),
              cursorColor: Colors.white70,
              decoration: InputDecoration(
                hintText: 'What\'s distracting you?',
                hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontWeight: FontWeight.w300,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              onSubmitted: (_) => _submitDistraction(),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _submitDistraction,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.15),
              ),
              child: Icon(Icons.check,
                  size: 16, color: Colors.white.withValues(alpha: 0.8)),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: _cancelAdding,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(Icons.close,
                  size: 16, color: Colors.white.withValues(alpha: 0.5)),
            ),
          ),
        ],
      ),
    );
  }
}
