import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/settings_controller.dart';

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
    this.isAnimatedButton = true,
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

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        if (!widget.isLoading && widget.onTap != null) {
          setState(() => _isPressed = true);
          // Play button press sound effect
          try {
            // final settingsController = Get.find<SettingsController>();
            // settingsController.playButtonPressSound();
          } catch (e) {
            // SettingsController might not be initialized yet, ignore
          }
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
              scale: _isPressed ? 0.95 : 1.0,
              duration: const Duration(milliseconds: 100),
              curve: Curves.easeOut,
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
    return Container(
      width: widget.isExpanded ? double.infinity : null,
      padding: EdgeInsets.symmetric(
        vertical: widget.isDense ? 10.r : 16.r,
        horizontal: 24.r,
      ),
      decoration: BoxDecoration(
        color: widget.borderedButtonColor != null
            ? Theme.of(context).colorScheme.onPrimary
            : widget.buttonColor ?? Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(10.r),
        border: widget.borderedButtonColor != null
            ? Border.all(color: widget.borderedButtonColor!)
            : null,
      ),
      child: widget.isExpanded
          ? Center(
              child: widget.isLoading
                  ? CircularProgressIndicator(
                      color: Theme.of(context).colorScheme.onPrimary,
                    )
                  : Text(
                      widget.buttonText,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: widget.borderedButtonColor ?? Colors.white,
                      ),
                    ),
            )
          : widget.isLoading
          ? CircularProgressIndicator(
              color: Theme.of(context).colorScheme.onPrimary,
            )
          : Text(
              widget.buttonText,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: widget.borderedButtonColor ?? Colors.white,
              ),
            ),
    );
  }
}
