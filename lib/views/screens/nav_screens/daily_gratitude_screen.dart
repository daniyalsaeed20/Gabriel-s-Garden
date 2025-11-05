import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/flower_controller.dart';
import 'package:gratitude_garden/controllers/gratitude_controller.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/utils/app_validators.dart';
import 'package:gratitude_garden/views/screens/streak_screen.dart';
import 'package:gratitude_garden/views/widgets/custom_app_bar.dart';
import 'package:gratitude_garden/views/widgets/custom_button.dart';
import 'package:gratitude_garden/views/widgets/custom_text_form_field.dart';
import 'package:gratitude_garden/views/widgets/daily_question_card.dart';
import 'package:gratitude_garden/views/widgets/flower_avatar.dart';

class DailyGratitudeScreen extends StatelessWidget {
  DailyGratitudeScreen({super.key, required this.gardenId});

  final String gardenId;

  final GratitudeController gratitudeController = Get.put(
    GratitudeController(),
    permanent: true,
  );
  final FlowerController flowerController = Get.put(FlowerController());
  final AuthController authController = Get.find<AuthController>();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Helper method to check if a flower is unlocked
  bool _isFlowerUnlocked(int flowerIndex) {
    final unlockedIds = authController.userModel?.unlockedFlowers ?? [];
    return unlockedIds.contains(flowerIndex.toString());
  }

  // Helper method to check if a flower is special
  bool _isSpecialFlower(int flowerIndex) {
    return flowerController.specialMapping.values.contains(flowerIndex);
  }

  // Helper method to get required streak day for a special flower
  int? _getRequiredStreakForSpecialFlower(int flowerIndex) {
    for (var entry in flowerController.specialMapping.entries) {
      if (entry.value == flowerIndex) {
        return entry.key;
      }
    }
    return null;
  }

  // Helper method to show kid-friendly alert for locked flowers
  void _showLockedFlowerAlert(
    BuildContext context,
    int flowerIndex,
    int currentStreak,
  ) {
    // Close any existing snackbar to prevent queueing
    Get.closeCurrentSnackbar();

    final isSpecial = _isSpecialFlower(flowerIndex);
    final requiredStreak = isSpecial
        ? _getRequiredStreakForSpecialFlower(flowerIndex)
        : null;

    String message;
    String title;

    if (isSpecial && requiredStreak != null) {
      final daysLeft = (requiredStreak - currentStreak).clamp(0, 999);
      if (daysLeft > 0) {
        title = '🌟 Special Flower Locked!';
        message =
            'You need a $requiredStreak-day streak to unlock this special flower! Keep writing your gratitude every day - just $daysLeft more day${daysLeft == 1 ? '' : 's'} to go! 🌸';
      } else {
        title = '🌟 Special Flower Locked!';
        message =
            'You need a $requiredStreak-day streak to unlock this special flower! Keep going! 🌸';
      }
    } else {
      title = '🔒 Flower Locked!';
      message =
          'This flower is locked! Keep writing your gratitude every day to unlock new flowers! 🌸';
    }

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      colorText: Theme.of(context).colorScheme.onPrimaryContainer,
      margin: EdgeInsets.all(16.w),
      borderRadius: 12.r,
      duration: const Duration(seconds: 5),
      isDismissible: true,
      animationDuration: const Duration(milliseconds: 300),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBar(title: 'Daily Gratitude'),
      body: Stack(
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
            padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
            child: Form(
              key: _formKey,
              child: GetBuilder<GratitudeController>(
                init: gratitudeController,
                builder: (gratitudeController) {
                  return GetBuilder<FlowerController>(
                    builder: (flowerController) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Divider(color: Theme.of(context).colorScheme.outline),
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // -------------------- Daily Question Card --------------------
                                  DailyQuestionCard(),
                                  SizedBox(height: 24.h),
                                  // -------------------- My Gratitude Entry --------------------
                                  Text(
                                    'My Gratitude Entry',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                  SizedBox(height: 10.h),
                                  CustomTextFormField(
                                    hintText: 'Type here!',
                                    fillColor: Theme.of(
                                      context,
                                    ).colorScheme.primary.withOpacity(0.07),
                                    borderColor: Theme.of(
                                      context,
                                    ).colorScheme.primary.withOpacity(0.07),
                                    controller: gratitudeController
                                        .gratitudeEntryTextController,
                                    validator: (value) =>
                                        AppValidators.validateNotEmpty(
                                          value,
                                          'Entry',
                                        ),
                                    minLines: 5,
                                  ),
                                  SizedBox(height: 30),
                                  // -------------------- All Flowers --------------------
                                  Text(
                                    'Change Attached Flower 🌸',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                  SizedBox(height: 10.h),
                                  FutureBuilder<(int, List<bool>)>(
                                    future: getStreakData(
                                      authController.userModel?.uid ?? '',
                                    ),
                                    builder: (context, snapshot) {
                                      final currentStreak =
                                          snapshot.data?.$1 ?? 0;

                                      // Sort flowers: unlocked first, then locked
                                      final unlockedIds =
                                          authController
                                              .userModel
                                              ?.unlockedFlowers ??
                                          [];
                                      final sortedFlowers =
                                          List.generate(
                                            FlowerController.allFlowers.length,
                                            (i) => i,
                                          )..sort((a, b) {
                                            final aUnlocked = unlockedIds
                                                .contains(a.toString());
                                            final bUnlocked = unlockedIds
                                                .contains(b.toString());
                                            // Unlocked flowers come first
                                            if (aUnlocked && !bUnlocked)
                                              return -1;
                                            if (!aUnlocked && bUnlocked)
                                              return 1;
                                            // Maintain original order within each group
                                            return a.compareTo(b);
                                          });

                                      return SizedBox(
                                        height: 95.h,
                                        child: ListView.separated(
                                          scrollDirection: Axis.horizontal,
                                          physics:
                                              const BouncingScrollPhysics(),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 4.w,
                                          ),
                                          separatorBuilder: (context, index) =>
                                              SizedBox(width: 5),
                                          itemCount: sortedFlowers.length,
                                          itemBuilder: (context, index) {
                                            final originalIndex =
                                                sortedFlowers[index];
                                            final FlowerModel flower =
                                                FlowerController
                                                    .allFlowers[originalIndex];
                                            final isUnlocked =
                                                _isFlowerUnlocked(
                                                  originalIndex,
                                                );
                                            final isLocked = !isUnlocked;

                                            return FlowerAvatar(
                                              flower: flower,
                                              isLocked: isLocked,
                                              onTap: isLocked
                                                  ? () =>
                                                        _showLockedFlowerAlert(
                                                          context,
                                                          originalIndex,
                                                          currentStreak,
                                                        )
                                                  : () => flowerController
                                                        .selectFlower(flower),
                                              isSelected:
                                                  isUnlocked &&
                                                  flower ==
                                                      flowerController
                                                          .selectedFlower,
                                            );
                                          },
                                        ),
                                      );
                                    },
                                  ),
                                  SizedBox(height: 16.h),
                                ],
                              ),
                            ),
                          ),
                          // -------------------- Submit Button --------------------
                          CustomButton(
                            buttonText: "Submit Gratitude",
                            isLoading: gratitudeController.isLoading,
                            onTap: () {
                              if (_formKey.currentState!.validate()) {
                                gratitudeController.submitGratitude(
                                  flower: flowerController.selectedFlower,
                                  gardenId: gardenId,
                                );
                              }
                            },
                          ),
                          SizedBox(height: 30.h),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
