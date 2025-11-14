import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NextMilestoneListTile extends StatelessWidget {
  const NextMilestoneListTile({
    super.key,
    required this.colorScheme,
    required this.nextUnlockType,
    required this.textTheme,
    required this.nextMilestone,
    required this.daysLeft,
    required this.streak,
  });

  final ColorScheme colorScheme;
  final String? nextUnlockType;
  final TextTheme textTheme;
  final int nextMilestone;
  final int daysLeft;
  final int streak;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.symmetric(vertical: 30.h, horizontal: 16.w),
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.primary.withOpacity(0.8)),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          Column(
            children: [
              Text(
                nextUnlockType == 'special'
                    ? "🌟 Special Flower Coming Soon!"
                    : "🌸 Next Flower Blooming Soon!",
                style: textTheme.titleMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                nextUnlockType == 'special'
                    ? "Reach $nextMilestone gratitudes to unlock a rare bloom!"
                    : "Keep sharing gratitude! You need $daysLeft more gratitude${daysLeft == 1 ? '' : 's'} to unlock a new flower!",
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onBackground.withOpacity(0.7),
                ),
              ),
              SizedBox(height: 10.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(50.r),
                child: LinearProgressIndicator(
                  value: (streak / nextMilestone).clamp(0, 1),
                  backgroundColor: colorScheme.outline.withOpacity(0.3),
                  color: nextUnlockType == 'special'
                      ? colorScheme.tertiary
                      : colorScheme.primary,
                  minHeight: 8.h,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
