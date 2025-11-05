import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/settings_controller.dart';
import 'package:gratitude_garden/views/widgets/custom_app_bar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomAppBar(title: 'Settings'),
              SizedBox(height: 24.h),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Card(
                        child: GetBuilder<SettingsController>(
                          builder: (controller) {
                            return SwitchListTile(
                              title: Text(
                                'Background Music',
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              subtitle: Text(
                                'Play background music continuously',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(fontSize: 12.sp),
                              ),
                              secondary: Icon(
                                Icons.music_note,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              value: controller.isMusicEnabled,
                              onChanged: (value) {
                                controller.toggleMusic(value);
                              },
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 24.r,
                                vertical: 8.r,
                              ),
                            );
                          },
                        ),
                      ),

                      // SizedBox(height: 10.h),
                      // Card(
                      //   child: GetBuilder<SettingsController>(
                      //     builder: (controller) {
                      //       return SwitchListTile(
                      //         title: Text(
                      //           'Sound Effects',
                      //           style: Theme.of(context).textTheme.bodyLarge,
                      //         ),
                      //         subtitle: Text(
                      //           'Play sound effects for button presses',
                      //           style: Theme.of(context).textTheme.bodySmall
                      //               ?.copyWith(fontSize: 12.sp),
                      //         ),
                      //         secondary: Icon(
                      //           Icons.volume_up,
                      //           color: Theme.of(context).colorScheme.primary,
                      //         ),
                      //         value: controller.isSoundEffectsEnabled,
                      //         onChanged: (value) {
                      //           controller.toggleSoundEffects(value);
                      //         },
                      //         contentPadding: EdgeInsets.symmetric(
                      //           horizontal: 24.r,
                      //           vertical: 8.r,
                      //         ),
                      //       );
                      //     },
                      //   ),
                      // ),
                    ],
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
