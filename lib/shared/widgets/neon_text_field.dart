import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

enum NeonFieldState { idle, focused, error, success }

class NeonTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final bool isPassword;
  final TextInputType keyboardType;
  final VoidCallback? onFocus;
  final VoidCallback? onUnfocus;
  final VoidCallback? onPasswordToggle;
  final String? errorText;
  final Widget? prefixIcon;
  final NeonFieldState fieldState;
  final bool obscureText;
  final ValueChanged<String>? onChanged;

  const NeonTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.onFocus,
    this.onUnfocus,
    this.onPasswordToggle,
    this.errorText,
    this.prefixIcon,
    this.fieldState = NeonFieldState.idle,
    this.obscureText = false,
    this.onChanged,
  });

  @override
  State<NeonTextField> createState() => _NeonTextFieldState();
}

class _NeonTextFieldState extends State<NeonTextField>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnim;
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _glowAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
      if (_focusNode.hasFocus) {
        _glowController.repeat(reverse: true);
        widget.onFocus?.call();
      } else {
        _glowController.stop();
        _glowController.animateBack(0);
        widget.onUnfocus?.call();
      }
    });
  }

  @override
  void dispose() {
    _glowController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Color get _borderColor {
    switch (widget.fieldState) {
      case NeonFieldState.error:
        return AppColors.error;
      case NeonFieldState.success:
        return AppColors.success;
      case NeonFieldState.focused:
        return AppColors.cyan;
      case NeonFieldState.idle:
        return _isFocused ? AppColors.cyan : AppColors.glassBorder;
    }
  }

  Color get _glowColor {
    switch (widget.fieldState) {
      case NeonFieldState.error:
        return AppColors.error;
      case NeonFieldState.success:
        return AppColors.success;
      default:
        return AppColors.cyan;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowAnim,
      builder: (context, child) {
        final isActive = _isFocused ||
            widget.fieldState == NeonFieldState.error ||
            widget.fieldState == NeonFieldState.success;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: _glowColor.withValues(alpha: 0.25 + 0.15 * _glowAnim.value),
                          blurRadius: 16,
                          spreadRadius: 0,
                        ),
                      ]
                    : [],
              ),
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                obscureText: widget.isPassword && widget.obscureText,
                keyboardType: widget.keyboardType,
                onChanged: widget.onChanged,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
                decoration: InputDecoration(
                  labelText: widget.label,
                  hintText: widget.hint,
                  prefixIcon: widget.prefixIcon != null
                      ? Padding(
                          padding: const EdgeInsets.all(12),
                          child: widget.prefixIcon,
                        )
                      : null,
                  suffixIcon: widget.isPassword
                      ? IconButton(
                          icon: Icon(
                            widget.obscureText
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.textMuted,
                            size: 20,
                          ),
                          onPressed: widget.onPasswordToggle,
                        )
                      : (widget.fieldState == NeonFieldState.success
                          ? const Icon(Icons.check_circle_outline,
                              color: AppColors.success, size: 20)
                          : null),
                  labelStyle: TextStyle(
                    color: isActive ? _glowColor : AppColors.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  hintStyle: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 14,
                  ),
                  filled: true,
                  fillColor: AppColors.glassFill,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: widget.fieldState == NeonFieldState.error
                          ? AppColors.error
                          : AppColors.glassBorder,
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: _borderColor, width: 1.5),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.error, width: 1.5),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.error, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                ),
              ),
            ),
            if (widget.errorText != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.error_outline,
                      size: 14, color: AppColors.error),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      widget.errorText!,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
