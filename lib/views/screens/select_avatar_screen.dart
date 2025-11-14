import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/avatar_controller.dart';
import 'package:gratitude_garden/models/user_model.dart';

class AvatarSelectionScreen extends StatelessWidget {
  final UserModel user;

  const AvatarSelectionScreen({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AvatarController(user));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Your Avatar'),
        actions: [
          // ✅ Only the save button depends on an observable (isSaving)
          Obx(() => controller.isSaving.value
              ? const Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                )
              : TextButton(
                  onPressed: controller.saveAvatar,
                  child: const Text('Save'),
                )),
        ],
      ),

      // ❌ Don't wrap the whole GridView in Obx
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: controller.avatarsList.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
          ),
          itemBuilder: (context, index) {
            final avatar = controller.avatarsList[index];

            // ✅ Only wrap the *item* that depends on selectedIndex
            return Obx(() {
              final isSelected = controller.selectedIndex.value == index;

              return GestureDetector(
                onTap: () => controller.selectAvatar(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color: isSelected ? Colors.green : Colors.transparent,
                      width: 3,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: isSelected
                        ? [BoxShadow(color: Colors.green.withOpacity(0.4), blurRadius: 8)]
                        : [],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(avatar, fit: BoxFit.cover),
                  ),
                ),
              );
            });
          },
        ),
      ),
    );
  }
}
