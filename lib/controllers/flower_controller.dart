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
          'Its large, showy flowers only last for one day, but the plant produces new buds continuously throughout its long blooming season.',
      imageUrl: AppImages.flower1,
    ),
    FlowerModel(
      name: 'Coreopsis',
      description: 'idual flowers, ropism).',
      imageUrl: AppImages.flower2,
    ),
    FlowerModel(
      name: 'Spiderwort',
      description:
          'Its beautiful flowers are irresistible to pollinators and are known for attracting hummingbirds and butterflies.',
      imageUrl: AppImages.flower3,
    ),
    FlowerModel(
      name: 'Apple Blossom White',
      description: 'a',
      imageUrl: AppImages.flower4,
    ),
    FlowerModel(
      name: 'Tiger Lily',
      description: 'a',
      imageUrl: AppImages.flower5,
    ),
    FlowerModel(
      name: 'Dahlia (Magenta-Purple)',
      description: 'a',
      imageUrl: AppImages.flower6,
    ),
    FlowerModel(
      name: 'Gerbera Daisy',
      description: 'a',
      imageUrl: AppImages.flower7,
    ),
    FlowerModel(name: 'Dahlia', description: 'a', imageUrl: AppImages.flower8),
    FlowerModel(name: 'Zinnia', description: 'a', imageUrl: AppImages.flower9),
    FlowerModel(
      name: 'Cherry Blossom',
      description: 'a',
      imageUrl: AppImages.flower10,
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

    // Not a streak that triggers unlock
    if (!unlockPlan.containsKey(streakCount)) return;

    final unlockType = unlockPlan[streakCount];
    final user = Get.find<AuthController>().userModel;
    final unlockedIds = user?.unlockedFlowers ?? [];

    int? newFlowerIndex;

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
