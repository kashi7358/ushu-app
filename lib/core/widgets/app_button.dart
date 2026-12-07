import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../utils/debouncer.dart';

class AppButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final double height;
  final double borderRadius;
  final Widget? icon;
  final int debounceTimeMs;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.height = 50,
    this.borderRadius = 12,
    this.icon,
    this.debounceTimeMs = 600,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  late final Throttler _throttler = Throttler(milliseconds: widget.debounceTimeMs);

  void _handlePress() {
    if (widget.isLoading || widget.onPressed == null) return;
    _throttler.run(widget.onPressed!);
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.backgroundColor ?? AppColors.primaryPurple;
    final fgColor = widget.textColor ?? Colors.white;

    return SizedBox(
      width: double.infinity,
      height: widget.height,
      child: ElevatedButton(
        onPressed: (widget.isLoading || widget.onPressed == null) ? null : _handlePress,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
          disabledBackgroundColor: bgColor.withValues(alpha: 0.6),
        ),
        child: widget.isLoading
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: fgColor,
                  strokeWidth: 2.2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    widget.icon!,
                    const SizedBox(width: 8),
                  ],
                  Text(
                    widget.text,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: fgColor,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
