
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/gratitude_controller.dart';
import 'package:gratitude_garden/utils/app_images.dart';

class DailyQuestionCard extends StatelessWidget {
   DailyQuestionCard({
    super.key,
  });

  final GratitudeController gratitudeController = Get.find<GratitudeController>();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.07),
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding: EdgeInsets.all(24.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Row(
            children: [
              Image.asset(AppImages.ai, width: 35.r, height: 35.r),
              SizedBox(width: 5.w),
              Expanded(
                child: Text(
                  'Reflect on this thought today.',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ],
          ),
          SizedBox(height: 5.h),

          Text(
            gratitudeController.todayQuestion,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
