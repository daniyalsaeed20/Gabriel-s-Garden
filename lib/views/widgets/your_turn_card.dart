import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/models/garden_model.dart';
import 'package:gratitude_garden/models/user_model.dart';
import 'package:gratitude_garden/utils/helpers.dart';
import 'package:gratitude_garden/views/screens/nav_screens/daily_gratitude_screen.dart';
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
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.07),
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding: EdgeInsets.all(10.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Turn to Cultivate',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              UserAvatar(
                avatarPath: avatarsList[owner.avatarIndex ?? 0],
                radius: 15.r,
              ),
              SizedBox(width: 5.w),
              owner.uid == (FirebaseAuth.instance.currentUser?.uid ?? '')
                  ? Text(
                      'Your Garden',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    )
                  : Text(
                      '${owner.displayName}\'s Garden',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            'It\'s your moment to add gratitude to the shared garden. What are you thankful for today?',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          SizedBox(height: 16.h),
          CustomButton(
            buttonText: 'Add Your Entry',
            isDense: true,
            buttonColor: Theme.of(context).colorScheme.primary.withOpacity(0.7),
            onTap: () => Get.to(()=>DailyGratitudeScreen(gardenId: garden.id??'',)),
          ),
        ],
      ),
    );
  }
}
