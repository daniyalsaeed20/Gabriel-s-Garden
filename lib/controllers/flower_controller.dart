import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/views/screens/flower_unlocked_page.dart';

class FlowerController extends GetxController {
  // Map old flower names to new flower names (for backward compatibility)
  static final Map<String, String> _oldToNewNameMap = {
    'Hibiscus': 'Rose',
    'Coreopsis': 'Tulip',
    'Spiderwort': 'Sunflower',
    'Apple Blossom White': 'Daisy',
    'Tiger Lily': 'Lily',
    'Dahlia (Magenta-Purple)': 'Daffodil',
    'Gerbera Daisy': 'Iris',
    'Dahlia': 'Petunia',
    'Zinnia': 'Buttercup',
    'Cherry Blossom': 'Cluster of Forget me nots',
  };

  /// Get flower by name, handling both old and new flower names
  static FlowerModel? getFlowerByName(String? flowerName) {
    if (flowerName == null) return null;

    // Try to find by current name first
    try {
      return allFlowers.firstWhere((flower) => flower.name == flowerName);
    } catch (e) {
      // If not found, try mapping old name to new name
      final mappedName = _oldToNewNameMap[flowerName];
      if (mappedName != null) {
        try {
          return allFlowers.firstWhere((flower) => flower.name == mappedName);
        } catch (e2) {
          return null;
        }
      }
      return null;
    }
  }

  static final List<FlowerModel> allFlowers = [
    FlowerModel(
      name: 'Rose',
      description:
          'Roses are classic and beautiful with a lovely smell! They come in many colors and have soft, delicate petals. Roses remind us that true beauty comes from being kind and gentle.',
      imageUrl: AppImages.unlockedFlower1,
      lockedImageUrl:
          AppImages.unlockedFlower1, // Use same image, UI will apply grayscale
    ),
    FlowerModel(
      name: 'Tulip',
      description:
          'Tulips have bright colors and stand tall and proud! They bloom in spring and come in almost every color you can imagine. Tulips teach us to stand tall and be proud of who we are!',
      imageUrl: AppImages.unlockedFlower2,
      lockedImageUrl:
          AppImages.unlockedFlower2, // Use same image, UI will apply grayscale
    ),
    FlowerModel(
      name: 'Sunflower',
      description:
          'Sunflowers are huge flowers that always face the sun! They grow so tall and bright, bringing joy wherever they bloom. Sunflowers remind us to always look for the bright side!',
      imageUrl: AppImages.unlockedFlower3,
      lockedImageUrl:
          AppImages.unlockedFlower3, // Use same image, UI will apply grayscale
    ),
    FlowerModel(
      name: 'Daisy',
      description:
          'Daisies are simple and happy with white petals and a sunny center! They grow everywhere and make everyone smile. Daisies show us that simple things can bring the most joy!',
      imageUrl: AppImages.unlockedFlower4,
      lockedImageUrl:
          AppImages.unlockedFlower4, // Use same image, UI will apply grayscale
    ),
    FlowerModel(
      name: 'Lily',
      description:
          'Lilies are elegant and graceful with big, beautiful petals! They smell amazing and come in many colors. Lilies remind us that being graceful and kind makes us truly beautiful!',
      imageUrl: AppImages.unlockedFlower5,
      lockedImageUrl:
          AppImages.unlockedFlower5, // Use same image, UI will apply grayscale
    ),
    FlowerModel(
      name: 'Daffodil',
      description:
          'Daffodils are bright yellow and are the first flowers of spring! They pop up when winter ends, bringing hope and happiness. Daffodils teach us that new beginnings are always exciting!',
      imageUrl: AppImages.unlockedFlower6,
      lockedImageUrl:
          AppImages.unlockedFlower6, // Use same image, UI will apply grayscale
    ),
    FlowerModel(
      name: 'Iris',
      description:
          'Irises have unique sword-like leaves and come in amazing colors! They stand tall and proud, showing off their beautiful petals. Irises remind us that being unique is something special!',
      imageUrl: AppImages.unlockedFlower7,
      lockedImageUrl:
          AppImages.unlockedFlower7, // Use same image, UI will apply grayscale
    ),
    FlowerModel(
      name: 'Petunia',
      description:
          'Petunias are cheerful flowers that bloom all summer long! They come in bright colors and love the sunshine. Petunias show us that staying cheerful makes every day brighter!',
      imageUrl: AppImages.unlockedFlower8,
      lockedImageUrl:
          AppImages.unlockedFlower8, // Use same image, UI will apply grayscale
    ),
    FlowerModel(
      name: 'Buttercup',
      description:
          'Buttercups are small, shiny yellow flowers that sparkle in the sun! They grow in fields and meadows, bringing brightness everywhere. Buttercups remind us that even small things can shine!',
      imageUrl: AppImages.unlockedFlower9,
      lockedImageUrl:
          AppImages.unlockedFlower9, // Use same image, UI will apply grayscale
    ),
    FlowerModel(
      name: 'Cluster of Forget me nots',
      description:
          'Forget-me-nots are tiny blue flowers that grow in beautiful clusters! Their name reminds us to remember the people we love. These little flowers show us that even small gestures can mean a lot!',
      imageUrl: AppImages.unlockedFlower10,
      lockedImageUrl:
          AppImages.unlockedFlower10, // Use same image, UI will apply grayscale
    ),
  ];

  FlowerModel selectedFlower = allFlowers.first;

  void selectFlower(FlowerModel flower) {
    selectedFlower = flower;
    update();
  }

  // Gratitude unlock thresholds: [1, 2, 3, 6, 9, 12, 15, 18, 21, 24]
  // Each number represents the total gratitudes required to unlock the next flower
  final List<int> gratitudeUnlockThresholds = [
    1,
    2,
    3,
    6,
    9,
    12,
    15,
    18,
    21,
    24,
  ];

  /// Called when gratitude count updates
  /// totalGratitudes: Total number of gratitude entries in the garden
  /// Unlocks flowers in sequence: Rose(0), Tulip(1), Sunflower(2), Daisy(3), Lily(4),
  /// Daffodil(5), Iris(6), Petunia(7), Buttercup(8), Cluster of Forget me nots(9)
  Future<void> checkAndUnlockFlower(int totalGratitudes) async {
    final uid = Get.find<AuthController>().userModel?.uid;
    if (uid == null) return;

    final user = Get.find<AuthController>().userModel;
    final unlockedIds = user?.unlockedFlowers ?? [];

    // Check if totalGratitudes matches any unlock threshold
    if (!gratitudeUnlockThresholds.contains(totalGratitudes)) {
      return; // No unlock at this gratitude count
    }

    // Determine which flower index to unlock based on threshold
    // Thresholds: [1, 2, 3, 6, 9, 12, 15, 18, 21, 24]
    // Maps to flowers: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
    final thresholdIndex = gratitudeUnlockThresholds.indexOf(totalGratitudes);

    // thresholdIndex corresponds to the flower index (0-9)
    if (thresholdIndex < 0 || thresholdIndex >= allFlowers.length) {
      return; // Invalid index
    }

    final newFlowerIndex = thresholdIndex;

    // Check if already unlocked - if so, don't unlock again
    if (unlockedIds.contains(newFlowerIndex.toString())) {
      return; // Already unlocked
    }

    // 🌼 Unlock and save
    unlockedIds.add(newFlowerIndex.toString());
    await DbServices.updateUserUnlockedFlowers(
      userId: uid,
      newFlowerId: newFlowerIndex.toString(),
    );

    // Update the user model in AuthController to reflect the new unlock
    user?.unlockedFlowers = unlockedIds;
    Get.find<AuthController>().update();

    final newFlower = allFlowers[newFlowerIndex];

    // 🎉 Show animation page
    Get.to(() => UnlockFlowerPage(flower: newFlower));
  }
}
