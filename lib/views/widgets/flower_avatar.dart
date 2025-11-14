import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/utils/app_theme.dart';

class FlowerAvatar extends StatefulWidget {
  const FlowerAvatar({
    super.key,
    required this.flower,
    this.onTap,
    this.isSelected = false,
    this.isLocked = false,
  });

  final FlowerModel flower;
  final void Function()? onTap;
  final bool isSelected;
  final bool isLocked;

  @override
  State<FlowerAvatar> createState() => _FlowerAvatarState();
}

class _FlowerAvatarState extends State<FlowerAvatar>
    with SingleTickerProviderStateMixin {
  late AnimationController _selectionController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _selectionController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _selectionController, curve: Curves.easeOutBack),
    );

    if (widget.isSelected) {
      _selectionController.forward();
    }
  }

  @override
  void didUpdateWidget(FlowerAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected != oldWidget.isSelected) {
      if (widget.isSelected) {
        _selectionController.forward();
      } else {
        _selectionController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _selectionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use locked image if flower is locked, otherwise use unlocked image
    final imageUrl = widget.isLocked && widget.flower.lockedImageUrl != null
        ? widget.flower.lockedImageUrl!
        : widget.flower.imageUrl ?? '';

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _selectionController,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              // height: 90.h,
              width: 100.w,
              padding: EdgeInsets.all(5.r),
              margin: EdgeInsets.all(5.r),
              decoration: BoxDecoration(
                border: Border.all(
                  color: widget.isSelected
                      ? AppTheme.accentPurple
                      : AppTheme.surfaceWhite,
                  width: 4.w,
                ),
                borderRadius: BorderRadius.circular(20.r),
                color: AppTheme.surfaceWhite,
              ),
              child: widget.isLocked
                  ? ColorFiltered(
                      colorFilter: const ColorFilter.matrix([
                        0.2126, 0.7152, 0.0722, 0, 0, // Red channel
                        0.2126, 0.7152, 0.0722, 0, 0, // Green channel
                        0.2126, 0.7152, 0.0722, 0, 0, // Blue channel
                        0, 0, 0, 1, 0, // Alpha channel
                      ]),
                      child: Opacity(
                        opacity: 0.6,
                        child: Image.asset(imageUrl, fit: BoxFit.contain),
                      ),
                    )
                  : Image.asset(imageUrl, fit: BoxFit.contain),
            ),
          );
        },
      ),
    );
  }
}
