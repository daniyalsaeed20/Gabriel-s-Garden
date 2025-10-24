import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/flower_controller.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/views/widgets/locked_unlocked_flower_card.dart';
import 'package:gratitude_garden/views/widgets/next_milestone_tile.dart';

class MyFlowersScreen extends StatelessWidget {
  const MyFlowersScreen({super.key, required this.streak});
  final int streak;
  @override
  Widget build(BuildContext context) {
    final flowerController = Get.find<FlowerController>();
    final authController = Get.find<AuthController>();
    final user = authController.userModel;

    final unlockedIds = user?.unlockedFlowers ?? [];

    final totalFlowers = FlowerController.allFlowers.length;
    final unlockedCount = unlockedIds.length;
    final progress = unlockedCount / totalFlowers;

    final nextMilestone = flowerController.unlockPlan.keys
        .where((streakDay) => streakDay > streak)
        .fold<int?>(null, (prev, e) => prev == null || e < prev ? e : prev);

    final nextUnlockType = nextMilestone != null
        ? flowerController.unlockPlan[nextMilestone]
        : null;

    final daysLeft = nextMilestone != null
        ? (nextMilestone - streak).clamp(0, 999)
        : 0;

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: Text("My Flower Garden 🌸", style: textTheme.headlineSmall),
        centerTitle: true,
      ),
      body: Column(
        children: [
          SizedBox(height: 12.h),

          // -------------------------- Header progress bar --------------------------
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              children: [
                Text(
                  "You’ve collected $unlockedCount of $totalFlowers flowers",
                  style: textTheme.bodyMedium,
                ),
                SizedBox(height: 8.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(50.r),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: colorScheme.outline.withOpacity(0.3),
                    color: colorScheme.primary,
                    minHeight: 8.h,
                  ),
                ),
                SizedBox(height: 18.h),
              ],
            ),
          ),

          // -------------------------- Flower Grid --------------------------
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(16.w),
              itemCount: FlowerController.allFlowers.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 16.h,
                crossAxisSpacing: 16.w,
              ),
              itemBuilder: (context, index) {
                final flower = FlowerController.allFlowers[index];
                final isUnlocked = unlockedIds.contains(index.toString());
                final isSpecial = flowerController.specialMapping.values
                    .contains(index);

                return GestureDetector(
                  onTap: isUnlocked
                      ? () => _showFlowerDetail(context, flower)
                      : null,
                  child: LockedUnlockFlowerCard(
                    isUnlocked: isUnlocked,
                    colorScheme: colorScheme,
                    isSpecial: isSpecial,
                    flower: flower,
                  ),
                );
              },
            ),
          ),

          // -------------------------- Next Bloom Section --------------------------
          if (nextMilestone != null)
            NextMilestoneListTile(
              colorScheme: colorScheme,
              nextUnlockType: nextUnlockType,
              textTheme: textTheme,
              nextMilestone: nextMilestone,
              daysLeft: daysLeft,
              streak: streak,
            ),
        ],
      ),
    );
  }

  void _showFlowerDetail(BuildContext context, FlowerModel flower) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(flower.imageUrl ?? '', height: 120.h),
            SizedBox(height: 12.h),
            Text(flower.name ?? '', style: textTheme.titleLarge),
            SizedBox(height: 6.h),
            Text(
              flower.description ?? '',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onBackground.withOpacity(0.7),
              ),
            ),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }
}
