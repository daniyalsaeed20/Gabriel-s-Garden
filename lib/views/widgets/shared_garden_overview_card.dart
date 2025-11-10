import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/controllers/shared_garden_controller.dart';
import 'package:gratitude_garden/models/garden_model.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
import 'package:gratitude_garden/views/widgets/custom_button.dart';

class SharedGardenOverviewCard extends StatelessWidget {
  const SharedGardenOverviewCard(this.myGarden, {super.key});
  final GardenModel myGarden;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
      ),
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Garden ',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 24.sp,
              letterSpacing: 0.5,
              shadows: [
                Shadow(
                  color: Colors.black.withOpacity(0.5),
                  offset: Offset(1, 1),
                  blurRadius: 10,
                ),
              ],
              fontFamily: 'Fredoka',
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'See how many flowers you and your friends have planted together!',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white,
              fontSize: 18.sp,
              letterSpacing: 0.3,
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Flowers Planted:',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white,
                  fontSize: 18.sp,
                  letterSpacing: 0.3,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${myGarden.totalEntries ?? 0}',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white,
                  fontSize: 20.sp,
                  letterSpacing: 0.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if ((myGarden.participantsList?.length ?? 0) > 2)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Friends in Garden:',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 18.sp,
                    letterSpacing: 0.3,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                Text(
                  ((myGarden.participantsList?.length ?? 1) - 1).toString(),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 20.sp,
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),

          SizedBox(height: 20.h),
          CustomButton(
            buttonText: 'Invite a Friend',
            buttonColor: AppTheme.secondaryOrange,
            isDense: true,
            isAnimatedButton: false,
            onTap: () {
              SharedGardenController.shareGarden(myGarden.id ?? '');
            },
          ),
        ],
      ),
    );
  }
}
