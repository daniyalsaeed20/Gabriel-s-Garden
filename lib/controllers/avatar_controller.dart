import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/home_controller.dart';
import 'package:gratitude_garden/models/user_model.dart';
import 'package:gratitude_garden/utils/app_images.dart';

class AvatarController extends GetxController {
  final UserModel user;
  AvatarController(this.user);

  final avatarsList = [
    AppImages.avatar1,
    AppImages.avatar2,
    AppImages.avatar3,
    AppImages.avatar4,
    AppImages.avatar5,
    AppImages.avatar6,
    AppImages.avatar7,
    AppImages.avatar8,
    AppImages.avatar9,
    AppImages.avatar10,
  ];

  var selectedIndex = 0.obs;
  var isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Clamp avatarIndex to valid range (0-9) for existing users who may have selected old avatars 11-15
    final userAvatarIndex = user.avatarIndex ?? 0;
    selectedIndex.value = userAvatarIndex.clamp(0, avatarsList.length - 1);
  }

  void selectAvatar(int index) {
    selectedIndex.value = index;
  }

  Future<void> saveAvatar() async {
    try {
      isSaving.value = true;

      await FirebaseFirestore.instance.collection('users').doc(user.uid).update(
        {'avatarIndex': selectedIndex.value},
      );

      user.avatarIndex = selectedIndex.value;

      // Update auth controller user model
      final authController = Get.find<AuthController>();
      authController.userModel?.avatarIndex = selectedIndex.value;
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
