import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/flower_controller.dart';
import 'package:gratitude_garden/controllers/gratitude_controller.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/utils/app_validators.dart';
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
  @override
  Widget build(BuildContext context) {
    final unlockedFlowers = FlowerController.allFlowers
        .where(
          (e) =>
              authController.userModel?.unlockedFlowers?.contains(
                FlowerController.allFlowers.indexOf(e).toString(),
              ) ??
              false,
        )
        .toList();
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      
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
                          CustomAppBar(title: 'Daily Gratitude'),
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
                                  // -------------------- Unlocked Flowers --------------------
                                  Text(
                                    'Attach Flower',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                  SizedBox(height: 10.h),
                                  SizedBox(
                                    height: 90,
                                    child: ListView.separated(
                                      primary: true,
                                      separatorBuilder: (context, index) =>
                                          SizedBox(width: 5),
                                      scrollDirection: Axis.horizontal,
                                      itemCount: unlockedFlowers.length,
                                      itemBuilder: (context, index) {
                                        final FlowerModel flower =
                                            unlockedFlowers[index];
                                        return FlowerAvatar(
                                          flower: flower,
                                          onTap: () => flowerController
                                              .selectFlower(flower),
                                          isSelected:
                                              flower ==
                                              flowerController.selectedFlower,
                                        );
                                      },
                                    ),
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
