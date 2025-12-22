import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/avatar_controller.dart';
import 'package:gratitude_garden/models/user_model.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
import 'package:gratitude_garden/views/widgets/modular_avatar.dart';

class AvatarSelectionScreen extends StatelessWidget {
  final UserModel user;

  const AvatarSelectionScreen({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AvatarController(user));

    // Category colors for tabs (vibrant kindergarten colors)
    final categoryColors = [
      const Color(0xFFFF6B6B), // Red for Skin
      const Color(0xFF4ECDC4), // Teal for Eyes
      const Color(0xFFFFE66D), // Yellow for Hair
      const Color(0xFFFF8B94), // Pink for Mouth
      const Color(0xFF95E1D3), // Mint for Shirt
    ];

    final categoryEmojis = ['👤', '👀', '💇', '😊', '👕'];
    final categoryNames = ['Skin', 'Eyes', 'Hair', 'Mouth', 'Shirt'];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4), // Light yellow background
      appBar: AppBar(
        title: const Text('Create Your Avatar'),
        backgroundColor: AppTheme.backgroundGreen,
        elevation: 0,
        actions: [
          Obx(
            () => controller.isSaving.value
                ? Padding(
                    padding: EdgeInsets.only(right: 16.w),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    ),
                  )
                : Container(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Large Live Preview Section
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: AppTheme.backgroundGreen,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Large Avatar Preview
                Obx(() {
                  // Observe individual values so GetX can track them
                  final skin = controller.selectedSkin.value;
                  final eyes = controller.selectedEyes.value;
                  final hair = controller.selectedHair.value;
                  final mouth = controller.selectedMouth.value;
                  final shirt = controller.selectedShirt.value;

                  final config = {
                    'skin': skin,
                    'eyes': eyes,
                    'hair': hair,
                    'mouth': mouth,
                    'shirt': shirt,
                  };

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    padding: EdgeInsets.all(20.r),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(
                        color: AppTheme.primaryGreen,
                        width: 5.w,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryGreen.withOpacity(0.3),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ModularAvatar(avatarConfig: config, size: 110),
                  );
                }),
                SizedBox(height: 16.h),
              ],
            ),
          ),

          // Category Tabs Section
          Container(
            height: 70.h,
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 5,
              itemBuilder: (context, index) {
                final isSelected = controller.selectedCategory.value == index;
                return GestureDetector(
                  onTap: () => controller.selectCategory(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: EdgeInsets.symmetric(horizontal: 6.w),
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? categoryColors[index]
                          : categoryColors[index].withOpacity(0.3),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: isSelected
                            ? Colors.white
                            : categoryColors[index],
                        width: isSelected ? 4.w : 2.w,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: categoryColors[index].withOpacity(0.5),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ]
                          : [],
                    ),
                    transform: Matrix4.identity()
                      ..scale(isSelected ? 1.05 : 1.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          categoryEmojis[index],
                          style: TextStyle(fontSize: 24.sp),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          categoryNames[index],
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Options Grid Section
          Expanded(
            child: Obx(() {
              final categoryIndex = controller.selectedCategory.value;

              // Get option count and selected index based on category
              int optionCount;
              int selectedIndex;
              switch (categoryIndex) {
                case 0:
                  optionCount = AvatarController.skinCount;
                  selectedIndex = controller.selectedSkin.value;
                  break;
                case 1:
                  optionCount = AvatarController.eyesCount;
                  selectedIndex = controller.selectedEyes.value;
                  break;
                case 2:
                  optionCount = AvatarController.hairCount;
                  selectedIndex = controller.selectedHair.value;
                  break;
                case 3:
                  optionCount = AvatarController.mouthCount;
                  selectedIndex = controller.selectedMouth.value;
                  break;
                case 4:
                  optionCount = AvatarController.shirtCount;
                  selectedIndex = controller.selectedShirt.value;
                  break;
                default:
                  optionCount = AvatarController.skinCount;
                  selectedIndex = controller.selectedSkin.value;
              }

              return Container(
                padding: EdgeInsets.all(16.w),
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 16.h,
                    crossAxisSpacing: 16.w,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: optionCount,
                  itemBuilder: (context, index) {
                    final optionIndex = index + 1; // Options start from 1
                    final isSelected = selectedIndex == optionIndex;

                    // Get the image path based on category
                    String imagePath;
                    switch (categoryIndex) {
                      case 0:
                        imagePath = AppImages.getSkinPath(optionIndex);
                        break;
                      case 1:
                        imagePath = AppImages.getEyesPath(optionIndex);
                        break;
                      case 2:
                        imagePath = AppImages.getHairPath(optionIndex);
                        break;
                      case 3:
                        imagePath = AppImages.getMouthPath(optionIndex);
                        break;
                      case 4:
                        imagePath = AppImages.getShirtPath(optionIndex);
                        break;
                      default:
                        imagePath = AppImages.getSkinPath(optionIndex);
                    }

                    return GestureDetector(
                      onTap: () {
                        controller.selectCurrentCategoryOption(optionIndex);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutBack,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: isSelected
                                ? categoryColors[categoryIndex]
                                : Colors.grey.withOpacity(0.3),
                            width: isSelected ? 4.w : 2.w,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: categoryColors[categoryIndex]
                                        .withOpacity(0.4),
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 4,
                                  ),
                                ],
                        ),
                        transform: Matrix4.identity()
                          ..scale(isSelected ? 1.1 : 1.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16.r),
                          child: Image.asset(
                            imagePath,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[200],
                                child: Icon(
                                  Icons.image_not_supported,
                                  size: 40.r,
                                  color: Colors.grey[400],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),

          // Save Button
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Obx(
              () => ElevatedButton(
                onPressed: controller.isSaving.value
                    ? null
                    : controller.saveAvatar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 18.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  elevation: 6,
                  shadowColor: AppTheme.primaryGreen.withOpacity(0.4),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, size: 28.r),
                    SizedBox(width: 12.w),
                    Text(
                      'Save',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
