import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/flower_controller.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/views/widgets/flower_avatar.dart';

class FlowerSelector extends StatelessWidget {
  final Function(FlowerModel) onFlowerSelected;
  final FlowerModel? selectedFlower;

  const FlowerSelector({
    super.key,
    required this.onFlowerSelected,
    this.selectedFlower,
  });

  bool _isFlowerUnlocked(int flowerIndex, List<String> unlockedIds) {
    return unlockedIds.contains(flowerIndex.toString());
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Builder(
      builder: (context) {
        final unlockedIds = authController.userModel?.unlockedFlowers ?? [];

        // Sort flowers: unlocked first, then locked
        final sortedFlowers =
            List.generate(FlowerController.allFlowers.length, (i) => i)
              ..sort((a, b) {
                final aUnlocked = unlockedIds.contains(a.toString());
                final bUnlocked = unlockedIds.contains(b.toString());
                if (aUnlocked && !bUnlocked) return -1;
                if (!aUnlocked && bUnlocked) return 1;
                return a.compareTo(b);
              });

        return GetBuilder<FlowerController>(
          builder: (flowerController) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Text(
                    '🌸 Choose Your Flower',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                SizedBox(
                  height: 100.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    separatorBuilder: (context, index) => SizedBox(width: 1.w),
                    itemCount: sortedFlowers.length,
                    itemBuilder: (context, index) {
                      final originalIndex = sortedFlowers[index];
                      final FlowerModel flower =
                          FlowerController.allFlowers[originalIndex];
                      final isUnlocked = _isFlowerUnlocked(
                        originalIndex,
                        unlockedIds,
                      );
                      final isLocked = !isUnlocked;
                      // Use the current selected flower from the controller
                      final currentSelectedFlower =
                          selectedFlower ?? flowerController.selectedFlower;
                      final isSelected =
                          currentSelectedFlower.name == flower.name;

                      return FlowerAvatar(
                        flower: flower,
                        isLocked: isLocked,
                        onTap: () {
                          // Allow locked flowers to be selected
                                flowerController.selectFlower(flower);
                                onFlowerSelected(flower);
                              },
                        isSelected: isSelected,
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
