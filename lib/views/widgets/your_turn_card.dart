import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/home_controller.dart';
import 'package:gratitude_garden/models/garden_model.dart';
import 'package:gratitude_garden/models/user_model.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
import 'package:gratitude_garden/utils/helpers.dart';
import 'package:gratitude_garden/views/widgets/custom_button.dart';
import 'package:gratitude_garden/views/widgets/user_avatar_circle.dart';

class YourTurnCard extends StatelessWidget {
  const YourTurnCard({super.key, required this.garden, required this.owner});

  final GardenModel garden;
  final UserModel owner;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
      ),
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(
                avatarPath: avatarsList[(owner.avatarIndex ?? 0).clamp(0, avatarsList.length - 1)],
                radius: 20.r,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  owner.uid == (FirebaseAuth.instance.currentUser?.uid ?? '')
                      ? 'Your Garden'
                      : '${owner.displayName}\'s Garden',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    // color: Colors.white,
                    fontSize: 18.sp,
                    letterSpacing: 0.3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),
          Text(
            'It\'s your turn to plant a flower!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              // color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 22.sp,
              letterSpacing: 0.5,
            ),
          ),
          // SizedBox(height: 12.h),
          // Text(
          //   'It\'s your turn to plant a flower! What makes you happy today?',
          //   style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          //     color: Colors.white,
          //     fontSize: 18.sp,
          //     letterSpacing: 0.3,
          //     height: 1.5,
          //     fontWeight: FontWeight.w500,
          //   ),
          // ),
          SizedBox(height: 20.h),
          CustomButton(
            buttonText: 'Plant My Flower',
            // isDense: true,
            buttonColor: AppTheme.secondaryOrange,
            onTap: () {
              final homeController = Get.find<HomeController>();
              homeController.toggleGratitudeFormForFriendsGarden(garden.id);
            },
          ),
        ],
      ),
    );
  }
}
