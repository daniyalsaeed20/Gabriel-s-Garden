import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/models/garden_model.dart';
import 'package:gratitude_garden/models/user_model.dart';
import 'package:gratitude_garden/utils/app_extentions.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
import 'package:gratitude_garden/utils/helpers.dart';
import 'package:gratitude_garden/views/widgets/user_avatar_circle.dart';

class FriendGardenCard extends StatelessWidget {
  const FriendGardenCard({
    required this.garden,
    required this.owner,
    super.key,
  });

  final GardenModel garden;
  final UserModel owner;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.07),
        ),
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding: EdgeInsets.all(10.r),
      width: 130.w,
      margin: EdgeInsets.only(right: 10.r),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          UserAvatar(
            avatarPath: avatarsList[(owner.avatarIndex ?? 0).clamp(0, avatarsList.length - 1)],
            radius: 30.r,
          ),
          Text(
            owner.displayName ?? '',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          if (garden.lastEntryAt != null)
            Text(
              'Last Entry: ${garden.lastEntryAt!.timeAgo()}',
              style: Theme.of(context).textTheme.labelSmall,
              textAlign: TextAlign.center,
            ),
          SizedBox(height: 5.h),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondary,
              borderRadius: BorderRadius.circular(16.r),
            ),
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
            child: Text(
              '${garden.gratitudeTurnName}\'s turn',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontSize: 12.sp),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
