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

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Builder(
      builder: (context) {
        final unlockedIds = authController.userModel?.unlockedFlowers ?? [];

        // Filter to only show unlocked flowers, sorted by index
        final unlockedFlowerIndices = List.generate(
          FlowerController.allFlowers.length,
          (i) => i,
        ).where((index) => unlockedIds.contains(index.toString())).toList()
          ..sort();

        return GetBuilder<FlowerController>(
          builder: (flowerController) {
            // Ensure first unlocked flower is selected by default if no selection exists
            if (unlockedFlowerIndices.isNotEmpty) {
              final firstUnlockedIndex = unlockedFlowerIndices.first;
              final firstUnlockedFlower = FlowerController.allFlowers[firstUnlockedIndex];
              final currentSelected = selectedFlower ?? flowerController.selectedFlower;
              
              // If selected flower is locked or not in unlocked list, select first unlocked
              final selectedIndex = FlowerController.allFlowers.indexWhere(
                (f) => f.name == currentSelected.name,
              );
              if (selectedIndex == -1 || !unlockedIds.contains(selectedIndex.toString())) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  flowerController.selectFlower(firstUnlockedFlower);
                });
              }
            }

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
                  child: unlockedFlowerIndices.isEmpty
                      ? Center(
                          child: Text(
                            'No flowers unlocked yet',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        )
                      : ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          separatorBuilder: (context, index) => SizedBox(width: 1.w),
                          itemCount: unlockedFlowerIndices.length,
                          itemBuilder: (context, index) {
                            final originalIndex = unlockedFlowerIndices[index];
                            final FlowerModel flower =
                                FlowerController.allFlowers[originalIndex];
                            // Use the current selected flower from the controller
                            final currentSelectedFlower =
                                selectedFlower ?? flowerController.selectedFlower;
                            final isSelected =
                                currentSelectedFlower.name == flower.name;

                            return FlowerAvatar(
                              flower: flower,
                              isLocked: false, // All shown flowers are unlocked
                              onTap: () {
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
