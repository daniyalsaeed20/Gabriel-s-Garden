import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/flower_controller.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/utils/helpers.dart';
import 'package:gratitude_garden/views/screens/my_flowers_screen.dart';
import 'package:gratitude_garden/views/screens/nav_screens/settings_screen.dart';
import 'package:gratitude_garden/views/screens/select_avatar_screen.dart';
import 'package:gratitude_garden/views/screens/streak_screen.dart';
import 'package:gratitude_garden/views/widgets/custom_button.dart';
import 'package:gratitude_garden/views/widgets/user_avatar_circle.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final AuthController authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 50.h),
              // ------------------------- Profile Info Card ------------------------
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Opacity(
                      opacity: 0.8,
                      child: Image.asset(
                        AppImages.garden,
                        width: double.infinity,
                        fit: BoxFit.fitWidth,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(24.r),
                      child: Column(
                        children: [
                          Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(bottom: 10, right: 10),
                                child: UserAvatar(
                                  avatarPath:
                                      avatarsList[authController
                                              .userModel
                                              ?.avatarIndex ??
                                          0],
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: () => Get.to(
                                    () => AvatarSelectionScreen(
                                      user: authController.userModel!,
                                    ),
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primaryContainer,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                        width: 2.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 6,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    padding: EdgeInsets.all(8.r),
                                    child: Icon(
                                      Icons.edit_square,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onPrimaryContainer,
                                      size: 24.sp,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            '${authController.userModel?.displayName}\'s Garden',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          SizedBox(height: 5.h),
                          Text(
                            'Growing gratitude, one flower at a time!',
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(fontSize: 12.sp),
                          ),
                          SizedBox(height: 8.h),
                          GestureDetector(
                            onTap: () =>
                                Get.to(() => StreakPage(fromProfile: true)),

                            child: Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.onPrimary,
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 20.w,
                                vertical: 5.h,
                              ),
                              child: FutureBuilder(
                                future: getStreakData(
                                  authController.userModel?.uid ?? '',
                                ),
                                builder: (context, asyncSnapshot) {
                                  return Text(
                                    '${asyncSnapshot.data?.$1 ?? 0} Day Streak',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(fontSize: 12.sp),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              // ------------------------- My Flowers Card ------------------------
              Card(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Opacity(
                      opacity: 0.8,
                      child: Image.asset(AppImages.flower10, height: 200.h),
                    ),
                    Padding(
                      padding: EdgeInsets.all(24.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'My Flower Collection',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            'You\'ve collected ${authController.userModel?.unlockedFlowers?.length ?? 0} out of ${FlowerController.allFlowers.length} unique gratitude flowers. Keep going!',
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(fontSize: 12.sp),
                          ),
                          SizedBox(height: 10.h),

                          LinearProgressIndicator(
                            value:
                                (authController
                                        .userModel
                                        ?.unlockedFlowers
                                        ?.length ??
                                    0) /
                                FlowerController.allFlowers.length,
                            minHeight: 8.h,
                            borderRadius: BorderRadius.circular(50.r),
                          ),
                          SizedBox(height: 10.h),
                          CustomButton(
                            buttonText: 'View My Flowers',
                            // buttonColor: Theme.of(
                            //   context,
                            // ).colorScheme.primary.withOpacity(0.7),
                            onTap: () async {
                              final a = await getStreakData(
                                authController.userModel?.uid ?? '',
                              );

                              Get.to(() => MyFlowersScreen(streak: a.$1));
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              // ------------------------- Settings Card ------------------------
              GestureDetector(
                onTap: () => Get.to(() => const SettingsScreen()),
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.r,
                      vertical: 16.r,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.settings,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        SizedBox(width: 20.w),
                        Text(
                          'Settings',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        Spacer(),
                        Icon(
                          Icons.chevron_right,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10.h),
              GestureDetector(
                onTap: () => Get.find<AuthController>().signOut(),
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.r,
                      vertical: 16.r,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: Colors.redAccent),
                        SizedBox(width: 20.w),
                        Text(
                          'Log out',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: Colors.redAccent),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
