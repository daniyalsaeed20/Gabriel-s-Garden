
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/models/garden_model.dart';
import 'package:gratitude_garden/views/widgets/user_avatar_circle.dart';

class FriendGardenCard extends StatelessWidget {
  const FriendGardenCard(
   this.gardenModel,
    {
    super.key,
  });

  final GardenModel gardenModel;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(
            context,
          ).colorScheme.primary.withOpacity(0.07),
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding: EdgeInsets.all(10.r),
      width: 130.w,
      margin: EdgeInsets.only(right: 10.r),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          UserAvatar(radius: 30.r),
          Text(
            'Anya',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          Text(
            'Last Entry: 2 days ago',
            style: Theme.of(context).textTheme.labelSmall,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 5.h),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondary,
              borderRadius: BorderRadius.circular(16.r),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: 20.w,
              vertical: 3.h,
            ),
            child: Text(
              '${gardenModel.gratitudeTurnName}\'s turn',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontSize: 12.sp),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
