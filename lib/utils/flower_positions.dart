/// Fixed positions for 30 flowers in the garden
/// Each position uses percentage-based coordinates that work on all screen sizes
/// Positions are ordered from bottom (larger flowers) to top (smaller flowers)
/// All positions are on the grass area (bottom 33% of screen)
class FlowerPosition {
  final double? leftPercent;
  final double? rightPercent;
  final double bottomPercent;

  const FlowerPosition({
    this.leftPercent,
    this.rightPercent,
    required this.bottomPercent,
  }) : assert(
         leftPercent != null || rightPercent != null,
         'Provide either leftPercent or rightPercent',
       );
}

/// 30 fixed flower positions distributed across the grass area
/// Positions avoid decor items:
/// - Bush: leftPercent: 0.38, bottomPercent: 0.26, width: ~0.28
/// - Tree: rightPercent: 0.0, bottomPercent: 0.26, width: ~0.4
/// - Sign Board: leftPercent: 0.0, bottomPercent: 0.28, width: ~0.3
///
/// Distribution:
/// - Bottom row (85%-95%): 10 positions (largest flowers)
/// - Middle row (75%-85%): 12 positions
/// - Top row (67%-75%): 8 positions (smallest flowers)
const List<FlowerPosition> flowerPositions = [
  // ------------ Bottom row - largest flowers (85%-95% from bottom) -------------
  FlowerPosition(leftPercent: 0.12, bottomPercent: 0.95), // 1
  FlowerPosition(leftPercent: 0.28, bottomPercent: 0.90), // 3
  FlowerPosition(leftPercent: 0.08, bottomPercent: 0.98), // 0
  FlowerPosition(
    leftPercent: 0.50,
    bottomPercent: 0.99,
  ), // 4 - center, avoiding decor
  FlowerPosition(leftPercent: 0.15, bottomPercent: 0.97), // 2
  FlowerPosition(leftPercent: 0.75, bottomPercent: 0.92), // 7
  FlowerPosition(leftPercent: 0.65, bottomPercent: 0.91), // 5
  FlowerPosition(leftPercent: 0.70, bottomPercent: 0.94), // 6
  FlowerPosition(leftPercent: 0.85, bottomPercent: 0.92), // 8
  FlowerPosition(leftPercent: 0.92, bottomPercent: 0.95), // 9
  // ------------ Middle row (75%-85% from bottom) -------------------------------
  FlowerPosition(leftPercent: 0.01, bottomPercent: 0.88), // 10
  FlowerPosition(leftPercent: 0.15, bottomPercent: 0.82), // 11
  FlowerPosition(leftPercent: 0.32, bottomPercent: 0.80), // 13 - avoiding bush
  FlowerPosition(leftPercent: 0.30, bottomPercent: 0.82), // 12
  FlowerPosition(leftPercent: 0.38, bottomPercent: 0.81), // 15
  FlowerPosition(leftPercent: 0.34, bottomPercent: 0.83), // 14
  FlowerPosition(leftPercent: 0.45, bottomPercent: 0.87), // 16
  FlowerPosition(leftPercent: 0.73, bottomPercent: 0.82), // 17
  FlowerPosition(leftPercent: 0.82, bottomPercent: 0.84), // 18
  FlowerPosition(leftPercent: 0.88, bottomPercent: 0.80), // 19
  FlowerPosition(leftPercent: 0.90, bottomPercent: 0.83), // 20
  FlowerPosition(leftPercent: 0.50, bottomPercent: 0.78), // 21 - center
  // ------------ Top row - smallest flowers (67%-75% from bottom) -------------
  FlowerPosition(leftPercent: 0.10, bottomPercent: 0.75), // 22
  FlowerPosition(
    leftPercent: 0.25,
    bottomPercent: 0.71,
  ), // 25 - avoiding decor items
  FlowerPosition(leftPercent: 0.23, bottomPercent: 0.73), // 23
  FlowerPosition(leftPercent: 0.26, bottomPercent: 0.73), // 24
  FlowerPosition(leftPercent: 0.58, bottomPercent: 0.715), // 26
  FlowerPosition(leftPercent: 0.57, bottomPercent: 0.73), // 27
  FlowerPosition(leftPercent: 0.60, bottomPercent: 0.73), // 28
  FlowerPosition(leftPercent: 0.90, bottomPercent: 0.72), // 29
];
