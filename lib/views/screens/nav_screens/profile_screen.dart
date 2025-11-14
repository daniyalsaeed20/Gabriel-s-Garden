import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/home_controller.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
import 'package:gratitude_garden/utils/helpers.dart';
import 'package:gratitude_garden/views/widgets/custom_button.dart';
import 'package:gratitude_garden/views/widgets/user_avatar_circle.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final AuthController authController = Get.find<AuthController>();
  final HomeController homeController = Get.find<HomeController>();

  @override
  Widget build(BuildContext context) {
    return Container(
      // color: AppTheme.accentPink,
      height: double.infinity,
      child: SafeArea(
        child: Stack(
          children: [
            // Full screen scrollable content
            SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Spacer for cross button
                  SizedBox(height: 60.h),
                  // Header section
                  // Row(
                  //   children: [
                  //     Container(
                  //       padding: EdgeInsets.all(12.r),
                  //       decoration: BoxDecoration(
                  //         color: AppTheme.surfaceWhite.withOpacity(0.3),
                  //         shape: BoxShape.circle,
                  //       ),
                  //       child: Text('👤', style: TextStyle(fontSize: 32.sp)),
                  //     ),
                  //     SizedBox(width: 16.w),
                  //     Expanded(
                  //       child: Text(
                  //         'My Profile',
                  //         style: Theme.of(context).textTheme.headlineSmall
                  //             ?.copyWith(
                  //               color: Colors.white,
                  //               fontWeight: FontWeight.w700,
                  //             ),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  Text(
                    'My Profile',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 32.h),
                  // Profile Info Card
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceWhite.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    padding: EdgeInsets.all(24.r),
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8.r),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceWhite,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 12.r,
                                spreadRadius: 2.r,
                              ),
                            ],
                          ),
                          child: UserAvatar(
                            avatarPath:
                                avatarsList[(authController
                                        .userModel
                                        ?.avatarIndex ??
                                    0).clamp(0, avatarsList.length - 1)],
                            radius: 50.r,
                          ),
                        ),
                        SizedBox(height: 20.h),
                        Text(
                          '${authController.userModel?.displayName ?? "Friend"}\'s Garden',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 24.sp,
                                letterSpacing: 0.5,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 20.h),
                        CustomButton(
                          buttonText: 'Change My Avatar',
                          buttonColor: AppTheme.primaryGreen,
                          onTap: () => homeController.toggleShowEditAvatar(),
                          // isDense: true,
                        ),
                        // SizedBox(height: 30.h),

                        // GestureDetector(
                        //   onTap: () =>
                        //       Get.to(() => StreakPage(fromProfile: true)),
                        //   child: Container(
                        //     decoration: BoxDecoration(
                        //       gradient: LinearGradient(
                        //         colors: [
                        //           AppTheme.secondaryYellow,
                        //           AppTheme.secondaryOrange,
                        //         ],
                        //       ),
                        //       borderRadius: BorderRadius.circular(20.r),
                        //       boxShadow: [
                        //         BoxShadow(
                        //           color: AppTheme.secondaryYellow.withOpacity(
                        //             0.4,
                        //           ),
                        //           blurRadius: 12.r,
                        //           spreadRadius: 2.r,
                        //         ),
                        //       ],
                        //     ),
                        //     padding: EdgeInsets.symmetric(
                        //       horizontal: 24.w,
                        //       vertical: 12.h,
                        //     ),
                        //     child: FutureBuilder(
                        //       future: getStreakData(
                        //         authController.userModel?.uid ?? '',
                        //       ),
                        //       builder: (context, asyncSnapshot) {
                        //         final streak = asyncSnapshot.data?.$1 ?? 0;
                        //         return Row(
                        //           mainAxisSize: MainAxisSize.min,
                        //           children: [
                        //             Text(
                        //               '🔥',
                        //               style: TextStyle(fontSize: 24.sp),
                        //             ),
                        //             SizedBox(width: 8.w),
                        //             Text(
                        //               '$streak Day Streak!',
                        //               style: Theme.of(context)
                        //                   .textTheme
                        //                   .titleMedium
                        //                   ?.copyWith(
                        //                     color: Colors.white,
                        //                     fontWeight: FontWeight.w700,
                        //                   ),
                        //             ),
                        //           ],
                        //         );
                        //       },
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                  SizedBox(height: 40.h),
                  // Leave Garden Button (exits app)
                  CustomButton(
                    buttonText: 'Leave Garden',
                    buttonColor: AppTheme.primaryGreen,
                    onTap: () {
                      Get.dialog(
                        Dialog(
                          backgroundColor: Colors.transparent,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceWhite,
                              borderRadius: BorderRadius.circular(24.r),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 20.r,
                                  spreadRadius: 4.r,
                                ),
                              ],
                            ),
                            padding: EdgeInsets.all(24.r),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('👋', style: TextStyle(fontSize: 48.sp)),
                                SizedBox(height: 16.h),
                                Text(
                                  'Leave Your Garden?',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 24.sp,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 12.h),
                                Text(
                                  'This will close the app. You can come back anytime! 🌸',
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(
                                        fontSize: 18.sp,
                                        color: AppTheme.textMedium,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 24.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomButton(
                                        buttonText: 'Stay',
                                        buttonColor: AppTheme.primaryGreen,
                                        onTap: () => Get.back(),
                                        isDense: true,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: CustomButton(
                                        buttonText: 'Leave',
                                        buttonColor: AppTheme.accentPink,
                                        isDense: true,
                                        onTap: () {
                                          Get.back();
                                          // Exit the app
                                          if (Platform.isAndroid) {
                                            SystemNavigator.pop();
                                          } else if (Platform.isIOS) {
                                            exit(0);
                                          } else {
                                            SystemNavigator.pop();
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 16.h),
                  // Sign Out Button (logs out user)
                  CustomButton(
                    buttonText: 'Sign Out',
                    buttonColor: AppTheme.accentPink,
                    onTap: () {
                      Get.dialog(
                        Dialog(
                          backgroundColor: Colors.transparent,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceWhite,
                              borderRadius: BorderRadius.circular(24.r),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 20.r,
                                  spreadRadius: 4.r,
                                ),
                              ],
                            ),
                            padding: EdgeInsets.all(24.r),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('🚪', style: TextStyle(fontSize: 48.sp)),
                                SizedBox(height: 16.h),
                                Text(
                                  'Sign Out?',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 24.sp,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 12.h),
                                Text(
                                  'You will need to sign in again to access your garden.',
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(
                                        fontSize: 18.sp,
                                        color: AppTheme.textMedium,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 24.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomButton(
                                        buttonText: 'Cancel',
                                        buttonColor: AppTheme.primaryGreen,
                                        onTap: () => Get.back(),
                                        isDense: true,
                                        isExpanded: false,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: CustomButton(
                                        buttonText: 'Sign Out',
                                        buttonColor: AppTheme.accentPink,
                                        isDense: true,
                                        isExpanded: false,
                                        onTap: () {
                                          Get.back();
                                          Get.find<AuthController>().signOut();
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            // Cross button at top right
            Positioned(
              top: 20.h,
              right: 20.w,
              child: GestureDetector(
                onTap: () => homeController.toggleShowProfile(),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceWhite,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 12.r,
                        spreadRadius: 2.r,
                      ),
                    ],
                  ),
                  padding: EdgeInsets.all(12.r),
                  child: Icon(
                    Icons.close,
                    color: AppTheme.primaryGreen,
                    size: 28.r,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
