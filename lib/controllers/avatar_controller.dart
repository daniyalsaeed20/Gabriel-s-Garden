import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/home_controller.dart';
import 'package:gratitude_garden/models/user_model.dart';

class AvatarController extends GetxController {
  final UserModel user;
  AvatarController(this.user);

  // Part counts
  static const int skinCount = 7;
  static const int eyesCount = 6;
  static const int hairCount = 7;
  static const int mouthCount = 7;
  static const int shirtCount = 7;

  // Current selections for each part
  var selectedSkin = 1.obs;
  var selectedEyes = 1.obs;
  var selectedHair = 1.obs;
  var selectedMouth = 1.obs;
  var selectedShirt = 1.obs;

  var isSaving = false.obs;
  var selectedCategory = 0.obs; // 0: Skin, 1: Eyes, 2: Hair, 3: Mouth, 4: Shirt

  @override
  void onInit() {
    super.onInit();
    // Load existing avatar config from user model
    final config = user.getAvatarConfig();
    selectedSkin.value = config['skin'] ?? 1;
    selectedEyes.value = config['eyes'] ?? 1;
    selectedHair.value = config['hair'] ?? 1;
    selectedMouth.value = config['mouth'] ?? 1;
    selectedShirt.value = config['shirt'] ?? 1;
  }

  // Get current avatar config
  Map<String, int> getAvatarConfig() {
    return {
      'skin': selectedSkin.value,
      'eyes': selectedEyes.value,
      'hair': selectedHair.value,
      'mouth': selectedMouth.value,
      'shirt': selectedShirt.value,
    };
  }

  // Select part methods
  void selectSkin(int index) {
    selectedSkin.value = index.clamp(1, skinCount);
  }

  void selectEyes(int index) {
    selectedEyes.value = index.clamp(1, eyesCount);
  }

  void selectHair(int index) {
    selectedHair.value = index.clamp(1, hairCount);
  }

  void selectMouth(int index) {
    selectedMouth.value = index.clamp(1, mouthCount);
  }

  void selectShirt(int index) {
    selectedShirt.value = index.clamp(1, shirtCount);
  }

  // Select category tab
  void selectCategory(int index) {
    selectedCategory.value = index.clamp(0, 4);
  }

  // Get options for current category
  int getCurrentCategoryCount() {
    switch (selectedCategory.value) {
      case 0:
        return skinCount;
      case 1:
        return eyesCount;
      case 2:
        return hairCount;
      case 3:
        return mouthCount;
      case 4:
        return shirtCount;
      default:
        return skinCount;
    }
  }

  // Get selected index for current category
  int getCurrentCategorySelection() {
    switch (selectedCategory.value) {
      case 0:
        return selectedSkin.value;
      case 1:
        return selectedEyes.value;
      case 2:
        return selectedHair.value;
      case 3:
        return selectedMouth.value;
      case 4:
        return selectedShirt.value;
      default:
        return selectedSkin.value;
    }
  }

  // Select option in current category
  void selectCurrentCategoryOption(int index) {
    switch (selectedCategory.value) {
      case 0:
        selectSkin(index);
        break;
      case 1:
        selectEyes(index);
        break;
      case 2:
        selectHair(index);
        break;
      case 3:
        selectMouth(index);
        break;
      case 4:
        selectShirt(index);
        break;
    }
  }

  Future<void> saveAvatar() async {
    try {
      isSaving.value = true;

      final config = getAvatarConfig();

      await FirebaseFirestore.instance.collection('users').doc(user.uid).update(
        {'avatarConfig': config},
      );

      // Update user model
      user.avatarConfig = config;

      // Update auth controller user model
      final authController = Get.find<AuthController>();
      authController.userModel?.avatarConfig = config;
      authController.update();

      // Toggle back to profile view
      final homeController = Get.find<HomeController>();
      homeController.toggleShowEditAvatar();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update avatar: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSaving.value = false;
    }
  }
}
