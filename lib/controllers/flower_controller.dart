import 'dart:math';

import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/views/screens/flower_unlocked_page.dart';

class FlowerController extends GetxController {
  static final List<FlowerModel> allFlowers = [
    FlowerModel(
      name: 'Hibiscus',
      description:
          'The hibiscus has big, beautiful petals that bloom for just one day! But don\'t worry — new ones appear every morning. It teaches us that every day brings something fresh and lovely.',
      imageUrl: AppImages.unlockedFlower1,
      lockedImageUrl: AppImages.lockedFlowerRed,
    ),
    FlowerModel(
      name: 'Coreopsis',
      description:
          'This bright yellow flower loves sunshine and never gives up, even in dry places. Butterflies adore it! It reminds us to smile and stay happy, no matter what.',
      imageUrl: AppImages.unlockedFlower2,
      lockedImageUrl: AppImages.lockedFlowerYellow,
    ),
    FlowerModel(
      name: 'Spiderwort',
      description:
          'Spiderwort opens its pretty blue flowers in the morning and closes them by afternoon. Bees and butterflies visit it all day! It shows us that each moment is special.',
      imageUrl: AppImages.unlockedFlower3,
      lockedImageUrl: AppImages.lockedFlowerBlue,
    ),
    FlowerModel(
      name: 'Apple Blossom White',
      description:
          'Apple blossoms smell sweet and soft, and they appear when spring begins. They stand for hope and new beginnings — just like when we start something new and exciting!',
      imageUrl: AppImages.unlockedFlower4,
      lockedImageUrl: AppImages.lockedFlowerWhite,
    ),
    FlowerModel(
      name: 'Tiger Lily',
      description:
          'The tiger lily is bright orange with cute spots, just like a tiger! It\'s a strong flower that stands tall and proud, reminding us to be brave and kind.',
      imageUrl: AppImages.unlockedFlower5,
      lockedImageUrl: AppImages.lockedFlowerRed,
    ),
    FlowerModel(
      name: 'Dahlia (Magenta-Purple)',
      description:
          'Dahlias have many colorful petals that make them look like fireworks! They remind us that we all have our own special sparkle and can make the world brighter.',
      imageUrl: AppImages.unlockedFlower6,
      lockedImageUrl: AppImages.lockedFlowerPurple,
    ),
    FlowerModel(
      name: 'Gerbera Daisy',
      description:
          'These happy flowers come in many bright colors and make everyone smile. Gerbera daisies show us how beautiful it is to share joy with others!',
      imageUrl: AppImages.unlockedFlower7,
      lockedImageUrl: AppImages.lockedFlowerLightPink,
    ),
    FlowerModel(
      name: 'Dahlia',
      description:
          'This dahlia is known for its big, soft petals and amazing colors. It teaches us that being kind and gentle makes us truly beautiful inside and out.',
      imageUrl: AppImages.unlockedFlower8,
      lockedImageUrl: AppImages.lockedFlowerLightPurple,
    ),
    FlowerModel(
      name: 'Zinnia',
      description:
          'Zinnias bloom all summer and love to be around friends — just like us! They remind us how wonderful it feels to have lasting friendships.',
      imageUrl: AppImages.unlockedFlower9,
      lockedImageUrl: AppImages.lockedFlowerLightYellow,
    ),
    FlowerModel(
      name: 'Cherry Blossom',
      description:
          'Cherry blossoms cover trees with soft pink petals every spring. They only stay for a short time, teaching us to enjoy beautiful moments while they last.',
      imageUrl: AppImages.unlockedFlower10,
      lockedImageUrl: AppImages.lockedFlowerPink,
    ),
  ];

  FlowerModel selectedFlower = allFlowers.first;

  void selectFlower(FlowerModel flower) {
    selectedFlower = flower;
    update();
  }

  // Hybrid unlock plan
  final Map<int, String> unlockPlan = {
    2: 'random',
    3: 'random',
    5: 'special',
    6: 'random',
    10: 'random',
    14: 'special',
    20: 'random',
    30: 'special',
  };

  final specialMapping = {
    6: 4, // Tiger Lily
    14: 9, // Cherry Blossom
    30: 5, // Dahlia (Magenta-Purple)
  };

  /// Called when streak updates
  Future<void> checkAndUnlockFlower(int streakCount) async {
    final uid = Get.find<AuthController>().userModel?.uid;
    if (uid == null) return;

    final user = Get.find<AuthController>().userModel;
    final unlockedIds = user?.unlockedFlowers ?? [];

    int? newFlowerIndex;

    // Check if garden has exactly one gratitude entry
    final gardenId = user?.myGardenId;
    if (gardenId != null) {
      final garden = await DbServices.getGarden(gardenId: gardenId);
      if (garden != null && garden.totalEntries == 1) {
        // 🌸 Unlock a random flower when garden has only one entry
        // final availableIndexes = List.generate(allFlowers.length, (i) => i)
        //   ..removeWhere((i) => unlockedIds.contains(i.toString()));

        // if (availableIndexes.isNotEmpty) {
        newFlowerIndex = Random().nextInt(allFlowers.length - 1);
        // }
      }
    }

    // If no unlock from entry count, check streak-based unlock
    if (newFlowerIndex == null) {
      // Not a streak that triggers unlock
      if (!unlockPlan.containsKey(streakCount)) return;

      final unlockType = unlockPlan[streakCount];

      if (unlockType == 'random') {
        // 🌸 Random flower (from unowned ones)
        final availableIndexes = List.generate(allFlowers.length, (i) => i)
          ..removeWhere((i) => unlockedIds.contains(i.toString()));

        if (availableIndexes.isEmpty) return;

        newFlowerIndex =
            availableIndexes[Random().nextInt(availableIndexes.length)];
      } else {
        // 🌹 Special flower — fixed index (e.g., index based on streak)
        // You can map specific streaks to specific flowers

        newFlowerIndex = specialMapping[streakCount];
        if (newFlowerIndex == null) return;
        if (unlockedIds.contains(newFlowerIndex.toString())) return;
      }
    }

    // 🌼 Unlock and save
    unlockedIds.add(newFlowerIndex.toString());
    await DbServices.updateUserUnlockedFlowers(
      userId: uid,
      newFlowerId: newFlowerIndex.toString(),
    );

    final newFlower = allFlowers[newFlowerIndex];

    // 🎉 Show animation page
    Get.off(() => UnlockFlowerPage(flower: newFlower));
  }
}
