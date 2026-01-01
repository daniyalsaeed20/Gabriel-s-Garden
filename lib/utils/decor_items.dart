import 'app_images.dart';

class DecorItemPlacement {
  final String assetPath;
  final double widthPercent;
  final double? topPercent;
  final double? bottomPercent;
  final double? leftPercent;
  final double? rightPercent;

  const DecorItemPlacement({
    required this.assetPath,
    required this.widthPercent,
    this.topPercent,
    this.bottomPercent,
    this.leftPercent,
    this.rightPercent,
  }) : assert(
         leftPercent != null || rightPercent != null,
         'Provide either leftPercent or rightPercent for positioning',
       ),
       assert(
         topPercent != null || bottomPercent != null,
         'Provide either topPercent or bottomPercent for vertical positioning',
       );
}

/// Ordered list; decor items unlock at 10, 20, 30 gratitude entries.
/// Total of 3 decor items: Tree (10), Bench (20), Sign Board (30).
/// Note: Tree stages upgrade silently at 15 entries (stage 2) and 20 entries (stage 3).
/// Bush appears silently when tree reaches stage 2 (15 entries).
const List<DecorItemPlacement> decorItemPlacements = [
  DecorItemPlacement(
    assetPath:
        AppImages.decorTreeStage1, // Will be replaced based on entry count
    widthPercent: 0.4,
    bottomPercent: 0.29,
    rightPercent: -0.05,
  ),
  DecorItemPlacement(
    assetPath: AppImages.decorBench,
    widthPercent: 0.22, // Reduced size for bench
    bottomPercent: 0.24, // Placed below the tree
    rightPercent: 0.1,
  ),
  DecorItemPlacement(
    assetPath: AppImages.decorSignBoard,
    widthPercent: 0.3,
    bottomPercent: 0.28,
    leftPercent: 0.0,
  ),
];

/// Bush placement (appears silently when tree reaches stage 2)
const DecorItemPlacement bushPlacement = DecorItemPlacement(
  assetPath: AppImages.decorButterflyBush,
  widthPercent: 0.20,
  bottomPercent: 0.265,
  leftPercent: 0.38,
);
