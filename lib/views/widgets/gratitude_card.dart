import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/flower_controller.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/models/user_model.dart';
import 'package:gratitude_garden/utils/app_extentions.dart';
import 'package:gratitude_garden/utils/helpers.dart';
import 'package:gratitude_garden/views/screens/gratitude_detail_screen.dart';
import 'package:gratitude_garden/views/widgets/user_avatar_circle.dart';
import 'package:gratitude_garden/views/widgets/animated_flower.dart';
import 'package:gratitude_garden/views/widgets/staggered_animation.dart';

class GratitudeCard extends StatelessWidget {
  const GratitudeCard({
    super.key,
    required this.gratitude,
    required this.userModel,
    this.index = 0,
  });

  final GratitudeEntryModel gratitude;
  final UserModel userModel;
  final int index;

  bool _isFlowerLocked(FlowerModel flower) {
    final authController = Get.find<AuthController>();
    final unlockedIds = authController.userModel?.unlockedFlowers ?? [];
    final flowerIndex = FlowerController.allFlowers.indexWhere(
      (f) => f.name == flower.name,
    );
    return flowerIndex == -1 || !unlockedIds.contains(flowerIndex.toString());
  }

  @override
  Widget build(BuildContext context) {
    FlowerModel? flower = FlowerController.getFlowerByName(gratitude.attachedFlower);
    if (flower == null) {
      flower = FlowerController.allFlowers.first; // Fallback to first flower
    }
    final isLocked = _isFlowerLocked(flower);
    
    return StaggeredAnimation(
      index: index,
      child: GestureDetector(
        onTap: () => Get.to(() => GratitudeDetailScreen(gratitude: gratitude)),
        child: Container(
          padding: EdgeInsets.all(10.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.07),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AnimatedFlower(
                flower: flower,
                height: 100.h,
                width: 100.w,
                animateOnMount: true,
                showFloating: true,
                isLocked: isLocked,
              ),
              Row(
                children: [
                  UserAvatar(
                    avatarPath: avatarsList[(userModel.avatarIndex ?? 0).clamp(0, avatarsList.length - 1)],
                    radius: 18,
                  ),
                  SizedBox(width: 10.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userModel.displayName ?? '',
                        style: Theme.of(context).textTheme.bodyMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        gratitude.createdAt!.timeAgo(),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
