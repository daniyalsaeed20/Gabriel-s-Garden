import 'dart:math';
import 'package:get/get.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/services/db_services.dart';

class GardenController extends GetxController {
  final List<GratitudeEntryModel> _gratitudeEntries = [];
  bool _isGardenViewMode = false;
  GratitudeEntryModel? _selectedEntry;

  // Maximum number of flowers that can fit in the garden
  // Based on grass area (bottom 1/3 of screen) and minimum spacing (80px)
  // User estimate: ~150 flowers can completely fill the grass area
  static const int MAX_GARDEN_FLOWERS = 150;

  List<GratitudeEntryModel> get gratitudeEntries => _gratitudeEntries;
  bool get isGardenViewMode => _isGardenViewMode;
  GratitudeEntryModel? get selectedEntry => _selectedEntry;

  /// Generate random position for a new flower in the garden
  /// Returns a position that avoids overlapping with existing flowers
  /// Flowers are constrained to the bottom 1/3 of the screen (grass section)
  Map<String, double> generateFlowerPosition(
    double screenWidth,
    double screenHeight,
  ) {
    final random = Random();

    // Define safe zones (avoid edges)
    // Use 5% to 95% to ensure flowers can appear across the full width
    final minX = screenWidth * 0.05;
    final maxX = screenWidth * 0.95;
    final minY = screenHeight * 0.67; // Bottom 1/3 starts (grass section)
    final maxY = screenHeight * 0.95; // Near bottom, leaving small margin

    // Try to find a position that doesn't overlap too much
    int attempts = 0;
    while (attempts < 50) {
      final x = minX + random.nextDouble() * (maxX - minX);
      final y = minY + random.nextDouble() * (maxY - minY);

      // Check if position is too close to existing flowers
      bool tooClose = false;
      for (var entry in _gratitudeEntries) {
        if (entry.positionX != null && entry.positionY != null) {
          final distance = sqrt(
            pow(x - entry.positionX!, 2) + pow(y - entry.positionY!, 2),
          );
          if (distance < 80) {
            // Minimum distance between flowers
            tooClose = true;
            break;
          }
        }
      }

      if (!tooClose) {
        return {'x': x, 'y': y};
      }
      attempts++;
    }

    // If we couldn't find a good position, return a random one anyway
    return {
      'x': minX + random.nextDouble() * (maxX - minX),
      'y': minY + random.nextDouble() * (maxY - minY),
    };
  }

  /// Load gratitude entries for the garden
  Future<void> loadGratitudeEntries(String gardenId) async {
    try {
      final query = DbServices.gratitudeEntriesQuery(gardenId: gardenId);
      final snapshot = await query.get();

      _gratitudeEntries.clear();
      for (var doc in snapshot.docs) {
        final entry = GratitudeEntryModel.fromDocumentSnapshot(doc);
        // If entry doesn't have position, generate one
        if (entry.positionX == null || entry.positionY == null) {
          // Use default screen dimensions for positioning (common mobile screen size)
          // These will be recalculated based on actual screen size when displayed
          final position = generateFlowerPosition(390, 844);
          entry.positionX = position['x'];
          entry.positionY = position['y'];
        }
        _gratitudeEntries.add(entry);
      }
      update();
    } catch (e) {
      print('Error loading gratitude entries: $e');
    }
  }

  /// Toggle garden view mode
  void toggleGardenViewMode() {
    _isGardenViewMode = !_isGardenViewMode;
    _selectedEntry = null;
    update();
  }

  /// Select a gratitude entry (when flower is tapped)
  void selectEntry(GratitudeEntryModel entry) {
    _selectedEntry = entry;
    update();
  }

  /// Clear selected entry
  void clearSelection() {
    _selectedEntry = null;
    update();
  }

  /// Add a new gratitude entry to the list
  void addGratitudeEntry(GratitudeEntryModel entry) {
    _gratitudeEntries.add(entry);
    update();
  }
}
