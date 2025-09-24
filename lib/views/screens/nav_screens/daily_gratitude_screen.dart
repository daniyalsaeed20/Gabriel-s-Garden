import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:gratitude_garden/controllers/gratitude_controller.dart';
import 'package:gratitude_garden/utils/app_validators.dart';
import 'package:gratitude_garden/views/widgets/custom_app_bar.dart';
import 'package:gratitude_garden/views/widgets/custom_button.dart';
import 'package:gratitude_garden/views/widgets/custom_text_form_field.dart';
import 'package:gratitude_garden/views/widgets/daily_question_card.dart';

class DailyGratitudeScreen extends StatelessWidget {
  DailyGratitudeScreen({super.key});

  final GratitudeController gratitudeController = Get.put(
    GratitudeController(),
    permanent: true,
  );

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: CustomAppBar(title: 'Daily Gratitude'),
      ),
      body: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
        child: Form(
          key: _formKey,
          child: GetBuilder<GratitudeController>(
            init: gratitudeController,
            builder: (gratitudeController) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // -------------------- Daily Question Card --------------------
                  DailyQuestionCard(),
                  SizedBox(height: 24.h),
                  // -------------------- My Gratitude Entry --------------------
                  Text(
                    'My Gratitude Entry',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  SizedBox(height: 10.h),
                  CustomTextFormField(
                    fillColor: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.07),
                    borderColor: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.07),
                    controller:
                        gratitudeController.gratitudeEntryTextController,
                    validator: (value) =>
                        AppValidators.validateNotEmpty(value, 'Entry'),
                    minLines: 5,
                  ),

                  SizedBox(height: 16.h),
                  // -------------------- Submit Button --------------------
                  CustomButton(
                    buttonText: "Submit Gratitude",
                    isLoading: gratitudeController.isLoading,
                    onTap: () {
                      if (_formKey.currentState!.validate()) {
                        gratitudeController.submitGratitude();
                      }
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
