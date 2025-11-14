import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/settings_controller.dart';
import 'package:gratitude_garden/utils/app_theme.dart';

class CustomButton extends StatefulWidget {
  const CustomButton({
    super.key,
    required this.buttonText,
    this.onTap,
    this.buttonColor,
    this.borderedButtonColor,
    this.isLoading = false,
    this.isExpanded = true,
    this.isDense = false,
    this.isAnimatedButton = false,
  });

  final String buttonText;
  final void Function()? onTap;
  final Color? buttonColor;
  final Color? borderedButtonColor;
  final bool isLoading;
  final bool isExpanded;
  final bool isDense;
  final bool isAnimatedButton;

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _playButtonSound() {
    try {
      // final settingsController = Get.find<SettingsController>();
      // settingsController.playButtonPressSound();
    } catch (e) {
      // SettingsController might not be initialized yet, ignore
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        if (!widget.isLoading && widget.onTap != null) {
          setState(() => _isPressed = true);
          _playButtonSound();
        }
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        if (!widget.isLoading) {
          widget.onTap?.call();
        }
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
      },
      child: widget.isAnimatedButton
          ? AnimatedScale(
              scale: _isPressed ? 0.92 : 1.0,
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOutBack,
              child: AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: !widget.isLoading && widget.onTap != null
                        ? _scaleAnimation.value
                        : 1.0,
                    child: child,
                  );
                },
                child: button_body(context),
              ),
            )
          : button_body(context),
    );
  }

  Container button_body(BuildContext context) {
    final buttonColor = widget.borderedButtonColor != null
        ? AppTheme.surfaceWhite
        : widget.buttonColor ?? AppTheme.primaryGreen;
    final textColor = widget.borderedButtonColor ?? Colors.white;

    return Container(
      width: widget.isExpanded ? double.infinity : null,
      padding: EdgeInsets.symmetric(
        vertical: widget.isDense ? 14.r : 20.r,
        horizontal: widget.isDense ? 20.r : 32.r,
      ),
      constraints: BoxConstraints(minHeight: 56.h),
      decoration: BoxDecoration(
        gradient: widget.borderedButtonColor == null
            ? LinearGradient(
                colors: [buttonColor, buttonColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: widget.borderedButtonColor != null
            ? AppTheme.surfaceWhite
            : null,
        borderRadius: BorderRadius.circular(24.r),
        border: widget.borderedButtonColor != null
            ? Border.all(color: widget.borderedButtonColor!, width: 3)
            : null,
        boxShadow: [
          BoxShadow(
            color: buttonColor.withOpacity(0.4),
            blurRadius: 12.r,
            spreadRadius: 2.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: widget.isExpanded
          ? Center(
              child: widget.isLoading
                  ? SizedBox(
                      width: 24.w,
                      height: 24.h,
                      child: CircularProgressIndicator(
                        color: textColor,
                        strokeWidth: 3,
                      ),
                    )
                  : Text(
                      widget.buttonText,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
            )
          : widget.isLoading
          ? SizedBox(
              width: 24.w,
              height: 24.h,
              child: CircularProgressIndicator(
                color: textColor,
                strokeWidth: 3,
              ),
            )
          : Text(
              widget.buttonText,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: textColor,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
    );
  }
}
