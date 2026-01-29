import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/flower_controller.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/utils/flower_positions.dart';
import 'package:gratitude_garden/views/widgets/animated_flower.dart';

class GardenFlowerWidget extends StatelessWidget {
  final GratitudeEntryModel entry;
  final VoidCallback? onTap;

  const GardenFlowerWidget({super.key, required this.entry, this.onTap});

  FlowerModel? _getFlowerFromEntry() {
    return FlowerController.getFlowerByName(entry.attachedFlower);
  }

  bool _isFlowerLocked(FlowerModel flower) {
    final authController = Get.find<AuthController>();
    final unlockedIds = authController.userModel?.unlockedFlowers ?? [];
    final flowerIndex = FlowerController.allFlowers.indexWhere(
      (f) => f.name == flower.name,
    );
    return flowerIndex == -1 || !unlockedIds.contains(flowerIndex.toString());
  }

  /// Calculate flower size based on position index to create perspective effect
  /// Flowers at the bottom (higher bottomPercent) are larger, flowers at the top are smaller
  double _calculateFlowerSize(BuildContext context) {
    if (entry.positionIndex == null ||
        entry.positionIndex! < 0 ||
        entry.positionIndex! >= flowerPositions.length) {
      // return 50.r; // Default size if no valid position
      return 45.r; // Default size if no valid position (increased from 40.r)
    }

    final position = flowerPositions[entry.positionIndex!];
    // final minSize = 35.r; // Smallest flower (farther, at top of grass)
    // final maxSize = 70.r; // Largest flower (nearer, at bottom)
    final minSize = 32.r; // Smallest flower (farther, at top of grass) - increased from 28.r
    final maxSize = 64.r; // Largest flower (nearer, at bottom) - increased from 56.r

    // Use bottomPercent to determine size
    // Higher bottomPercent (closer to 1.0) = larger flower
    // Lower bottomPercent (closer to 0.67) = smaller flower
    final minBottomPercent = 0.67; // Top of grass area
    final maxBottomPercent = 0.95; // Bottom of grass area

    final normalizedBottom =
        (position.bottomPercent - minBottomPercent) /
        (maxBottomPercent - minBottomPercent);

    // Clamp normalized value between 0 and 1
    final clampedNormalized = normalizedBottom.clamp(0.0, 1.0);

    // Bottom flowers (clampedNormalized = 1) are larger, top flowers (clampedNormalized = 0) are smaller
    final size = minSize + (maxSize - minSize) * clampedNormalized;

    return size;
  }

  @override
  Widget build(BuildContext context) {
    final flower = _getFlowerFromEntry();
    if (flower == null) return const SizedBox.shrink();
    final isLocked = _isFlowerLocked(flower);
    final flowerSize = _calculateFlowerSize(context);

    // Get position from flowerPositions array
    if (entry.positionIndex == null ||
        entry.positionIndex! < 0 ||
        entry.positionIndex! >= flowerPositions.length) {
      return const SizedBox.shrink(); // Invalid position index
    }

    final position = flowerPositions[entry.positionIndex!];
    final screenSize = MediaQuery.of(context).size;

    // Calculate actual positions from percentages
    // Note: bottomPercent represents distance from top (0.67-0.95 = grass area)
    // But Positioned.bottom needs distance from bottom, so we invert it
    final double? left = position.leftPercent != null
        ? screenSize.width * position.leftPercent!
        : null;
    final double? right = position.rightPercent != null
        ? screenSize.width * position.rightPercent!
        : null;
    // Convert from top percentage to bottom distance
    // bottomPercent 0.95 (95% from top) = 0.05 (5% from bottom) = on grass
    // bottomPercent 0.67 (67% from top) = 0.33 (33% from bottom) = on grass
    final bottom = screenSize.height * (1.0 - position.bottomPercent);

    final flowerWidget = SizedBox(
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
    );

    return Positioned(
      left: left,
      right: right,
      bottom: bottom,
      child: onTap != null
          ? GestureDetector(onTap: onTap, child: flowerWidget)
          : flowerWidget,
    );
  }
}
