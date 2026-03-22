import 'package:flutter/material.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';

/// Editable notes card for the task detail screen.
///
/// Shows the note text in a `TextField` (max 200 chars) with a live
/// character counter. Changes are committed when the field loses focus,
/// so the caller can persist them (offline-first via bloc).
class NotesSection extends StatefulWidget {
  final String noteText;
  final ValueChanged<String>? onChanged;

  const NotesSection({
    super.key,
    required this.noteText,
    this.onChanged,
  });

  @override
  State<NotesSection> createState() => _NotesSectionState();
}

class _NotesSectionState extends State<NotesSection> {
  static const _maxLength = 200;

  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.noteText);
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant NotesSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sync text if parent rebuilt with new data while not editing
    if (!_isEditing && oldWidget.noteText != widget.noteText) {
      _controller.text = widget.noteText;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus && _isEditing) {
      // Lost focus → commit changes
      _commitChanges();
      setState(() => _isEditing = false);
    }
  }

  void _startEditing() {
    setState(() => _isEditing = true);
    // Request focus after the frame so the TextField is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void _commitChanges() {
    final text = _controller.text.trim();
    if (text != widget.noteText) {
      widget.onChanged?.call(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final charCount = _controller.text.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ──
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'NOTES',
                style: TextStyle(
                  color: AppPalette.textSub,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              Row(
                children: [
                  if (_isEditing)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Text(
                        '$charCount/$_maxLength',
                        style: TextStyle(
                          color: charCount >= _maxLength
                              ? Colors.redAccent
                              : AppPalette.textSub,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  GestureDetector(
                    onTap: _isEditing
                        ? () {
                            _commitChanges();
                            _focusNode.unfocus();
                            setState(() => _isEditing = false);
                          }
                        : _startEditing,
                    child: Text(
                      _isEditing ? 'Done' : 'Edit',
                      style: const TextStyle(
                        color: AppPalette.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // ── Card ──
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppPalette.cardLight,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: _isEditing ? _buildEditor() : _buildReadOnly(),
        ),
      ],
    );
  }

  Widget _buildEditor() {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      maxLength: _maxLength,
      maxLines: null,
      minLines: 3,
      onChanged: (_) => setState(() {}), // refresh char counter
      style: const TextStyle(
        color: Color(0xFF334155),
        fontSize: 14,
        height: 1.5,
      ),
      decoration: const InputDecoration(
        hintText: 'Add a note…',
        hintStyle: TextStyle(
          color: Color(0xFFB0BEC5),
          fontSize: 14,
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        counterText: '', // hide default counter (we show our own)
        isDense: true,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildReadOnly() {
    if (_controller.text.isEmpty) {
      return GestureDetector(
        onTap: _startEditing,
        child: const Text(
          'Tap to add a note…',
          style: TextStyle(
            color: Color(0xFFB0BEC5),
            fontSize: 14,
            height: 1.5,
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: _startEditing,
      child: Text(
        _controller.text,
        style: const TextStyle(
          color: AppPalette.textSub,
          fontSize: 14,
          height: 1.5,
        ),
      ),
    );
  }
}
