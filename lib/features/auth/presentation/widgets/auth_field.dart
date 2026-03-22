import 'package:flutter/material.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';

class AuthField extends StatefulWidget {
  final String hintText;
  final TextEditingController controller;
  final bool isObscureText;
  final String? Function(String?)? validator;
  final String? externalError;

  const AuthField({
    super.key,
    required this.hintText,
    required this.controller,
    this.isObscureText = false,
    this.validator,
    this.externalError,
  });

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> with SingleTickerProviderStateMixin {
  final FocusNode _focusNode = FocusNode();
  String? _internalErrorText;
  bool _hasBeenEdited = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    _focusNode.addListener(_onFocusChange);
    
    if (widget.externalError != null) {
      _animationController.forward();
    }
  }

  @override
  void didUpdateWidget(AuthField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.externalError != oldWidget.externalError) {
      if (widget.externalError != null) {
        _animationController.forward();
      } else if (_internalErrorText == null) {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      // User focused on field - hide internal error
      if (_internalErrorText != null) {
        setState(() {
          _internalErrorText = null;
        });
        if (widget.externalError == null) {
          _animationController.reverse();
        }
      }
    } else {
      // User blurred field - validate
      if (_hasBeenEdited) {
        _validateField();
      }
    }
  }

  void _validateField() {
    if (widget.validator != null) {
      final error = widget.validator!(widget.controller.text);
      setState(() {
        _internalErrorText = error;
      });
      if (error != null || widget.externalError != null) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayError = _internalErrorText ?? widget.externalError;
    final hasError = displayError != null && displayError.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppPalette.white,
            borderRadius: BorderRadius.circular(9999), // Pill shape
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            obscureText: widget.isObscureText,
            onChanged: (value) {
              _hasBeenEdited = true;
            },
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: const TextStyle(color: Colors.grey),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 20,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              errorStyle: const TextStyle(height: 0, color: Colors.transparent), // Hide built-in error text
            ),
            validator: (value) {
              // This is called by Form.validate()
              _hasBeenEdited = true;
              final error = widget.validator?.call(value);
              // Manually set error and animate
              WidgetsBinding.instance.addPostFrameCallback((_) {
                setState(() {
                  _internalErrorText = error;
                });
                if (error != null || widget.externalError != null) {
                  _animationController.forward();
                } else {
                  _animationController.reverse();
                }
              });
              return null; // Return null to prevent built-in error display & resize
            },
          ),
        ),
        // Error message outside the field
        Visibility(
          visible: hasError,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Padding(
              padding: const EdgeInsets.only(left: 16, top: 8),
              child: Text(
                displayError ?? '',
                style: const TextStyle(
                  color: Color(0xFFFF4D4F), // Professional red
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
