import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/flower_controller.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/views/widgets/animated_flower.dart';

class GardenFlowerWidget extends StatelessWidget {
  final GratitudeEntryModel entry;
  final VoidCallback? onTap;

  const GardenFlowerWidget({super.key, required this.entry, this.onTap});

  FlowerModel? _getFlowerFromEntry() {
    if (entry.attachedFlower == null) return null;

    try {
      return FlowerController.allFlowers.firstWhere(
        (flower) => flower.name == entry.attachedFlower,
      );
    } catch (e) {
      return null;
    }
  }

  bool _isFlowerLocked(FlowerModel flower) {
    final authController = Get.find<AuthController>();
    final unlockedIds = authController.userModel?.unlockedFlowers ?? [];
    final flowerIndex = FlowerController.allFlowers.indexWhere(
      (f) => f.name == flower.name,
    );
    return flowerIndex == -1 || !unlockedIds.contains(flowerIndex.toString());
  }

  /// Calculate flower size based on Y position to create perspective effect
  /// Flowers at the bottom (nearer) are larger, flowers at the top (farther) are smaller
  double _calculateFlowerSize(BuildContext context) {
    if (entry.positionY == null) return 70.r; // Default size if no position

    final screenHeight = MediaQuery.of(context).size.height;
    final minY = screenHeight * 0.67; // Bottom 1/3 starts (grass section)
    final maxY = screenHeight * 0.95; // Near bottom
    final minSize = 50.r; // Smallest flower (farther, at top of grass)
    final maxSize = 100.r; // Largest flower (nearer, at bottom)

    final y = entry.positionY!;

    // Clamp Y position to valid range
    final clampedY = y.clamp(minY, maxY);

    // Calculate normalized position (0 = top of grass, 1 = bottom)
    final normalizedY = (clampedY - minY) / (maxY - minY);

    // Bottom flowers (normalizedY = 1) are larger, top flowers (normalizedY = 0) are smaller
    // size = minSize + (maxSize - minSize) * normalizedY
    final size = minSize + (maxSize - minSize) * normalizedY;

    return size;
  }

  @override
  Widget build(BuildContext context) {
    final flower = _getFlowerFromEntry();
    if (flower == null) return const SizedBox.shrink();
    final isLocked = _isFlowerLocked(flower);
    final flowerSize = _calculateFlowerSize(context);

    return Positioned(
      left: entry.positionX ?? 0,
      top: entry.positionY ?? 0,
      child: onTap != null
          ? GestureDetector(
              onTap: onTap,
              child: SizedBox(
                width: flowerSize,
                height: flowerSize,
                child: AnimatedFlower(
                  flower: flower,
                  height: flowerSize,
                  width: flowerSize,
                  showFloating: false, // No floating, only slow bloom animation
                  animateOnMount: true, // Bloom once on first load
                  onTap: onTap,
                  isLocked: isLocked,
                ),
              ),
            )
          : SizedBox(
              width: flowerSize,
              height: flowerSize,
              child: AnimatedFlower(
                flower: flower,
                height: flowerSize,
                width: flowerSize,
                showFloating: false, // No floating, only slow bloom animation
                animateOnMount: true, // Bloom once on first load
                onTap: null, // Not clickable
                isLocked: isLocked,
              ),
            ),
    );
  }
}
