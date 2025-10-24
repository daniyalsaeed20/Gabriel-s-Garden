import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/models/flower_model.dart';

class LockedUnlockFlowerCard extends StatelessWidget {
  const LockedUnlockFlowerCard({
    super.key,
    required this.isUnlocked,
    required this.colorScheme,
    required this.isSpecial,
    required this.flower,
  });

  final bool isUnlocked;
  final ColorScheme colorScheme;
  final bool isSpecial;
  final FlowerModel flower;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: isUnlocked
            ? colorScheme.surface
            : colorScheme.outline.withOpacity(0.1),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: colorScheme.outline,
          width: isSpecial ? 2 : 1.2,
        ),
        boxShadow: isUnlocked
            ? [
                BoxShadow(
                  color: colorScheme.primary.withOpacity(0.12),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ]
            : [],
      ),
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Padding(
            padding: EdgeInsets.all(10.w),
            child: Image.asset(flower.imageUrl ?? '', fit: BoxFit.contain),
          ),
          if (!isUnlocked)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(5.r),
                  bottomRight: Radius.circular(16.r),
                ),
                color: colorScheme.primary.withOpacity(0.6),
              ),
              padding: EdgeInsets.all(3.r),
              child: Icon(
                Icons.lock_outline,
                color: colorScheme.outline,
                size: 20.sp,
              ),
            ),
          if (isSpecial)
            Positioned(
              top: 6.h,
              right: 6.w,
              child: Icon(
                Icons.star_rounded,
                color: colorScheme.tertiary,
                size: 18.sp,
              ),
            ),
        ],
      ),
    );
  }
}
