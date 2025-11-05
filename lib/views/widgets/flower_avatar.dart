import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/models/flower_model.dart';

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
  late Animation<double> _glowAnimation;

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

    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _selectionController, curve: Curves.easeOut),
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
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _selectionController,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              decoration: BoxDecoration(shape: BoxShape.circle),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: widget.isLocked ? 0.7 : 1.0,
                    child: CircleAvatar(
                      radius: 43,
                      backgroundColor: widget.isSelected
                          ? colorScheme.tertiary
                          : colorScheme.secondary,
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: Theme.of(
                          context,
                        ).scaffoldBackgroundColor,
                        backgroundImage: AssetImage(widget.flower.imageUrl!),
                      ),
                    ),
                  ),
                  if (widget.isLocked)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colorScheme.primary.withOpacity(0.9),
                          border: Border.all(
                            color: colorScheme.outline,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.all(5.r),
                        child: Icon(
                          Icons.lock_outline,
                          color: Colors.white,
                          size: 18.sp,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
