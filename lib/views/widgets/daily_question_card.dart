
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/gratitude_controller.dart';
import 'package:gratitude_garden/utils/app_images.dart';

class DailyQuestionCard extends StatefulWidget {
  const DailyQuestionCard({
    super.key,
  });

  @override
  State<DailyQuestionCard> createState() => _DailyQuestionCardState();
}

class _DailyQuestionCardState extends State<DailyQuestionCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  final GratitudeController gratitudeController = Get.find<GratitudeController>();

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: Curves.easeOut,
      ),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOut,
        builder: (context, value, child) {
          return Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          );
        },
        child: Container(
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
        ),
      ),
    );
  }
}
