import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/models/flower_model.dart';

class FlowerAvatar extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Opacity(
            opacity: isLocked ? 0.7 : 1.0,
            child: CircleAvatar(
              radius: isSelected ? 44 : 43,
              backgroundColor: isSelected
                  ? colorScheme.tertiary
                  : colorScheme.secondary,
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                backgroundImage: AssetImage(flower.imageUrl!),
              ),
            ),
          ),
          if (isLocked)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorScheme.primary.withOpacity(0.9),
                  border: Border.all(color: colorScheme.outline, width: 2),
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
    );
  }
}
