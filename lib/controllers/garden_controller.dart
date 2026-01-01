import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:gratitude_garden/utils/decor_items.dart';
import 'package:gratitude_garden/views/screens/decor_unlocked_page.dart';

class GardenController extends GetxController {
  final List<GratitudeEntryModel> _gratitudeEntries = [];
  bool _isGardenViewMode = false;
  GratitudeEntryModel? _selectedEntry;

  // Maximum number of flowers that can fit in the garden
  // Based on grass area (bottom 1/3 of screen) and minimum spacing (80px)
  static const int MAX_GARDEN_FLOWERS = 30;

  List<GratitudeEntryModel> get gratitudeEntries => _gratitudeEntries;
  bool get isGardenViewMode => _isGardenViewMode;
  GratitudeEntryModel? get selectedEntry => _selectedEntry;

  /// Get the position index for a new flower based on total entries
  /// Returns index 0-29 corresponding to flowerPositions array
  /// totalEntries is the current count BEFORE adding the new entry
  int getFlowerPositionIndex(int totalEntries) {
    // totalEntries is the count of existing entries
    // So the new entry will be at index = totalEntries (0-indexed)
    // 1st entry: totalEntries = 0 → index = 0
    // 2nd entry: totalEntries = 1 → index = 1
    // 3rd entry: totalEntries = 2 → index = 2
    final index = totalEntries;
    // Ensure index doesn't exceed maximum
    return index.clamp(0, MAX_GARDEN_FLOWERS - 1);
  }

  /// Legacy method - kept for backward compatibility but deprecated
  @Deprecated('Use getFlowerPositionIndex instead')
  Map<String, double> generateFlowerPosition(
    double screenWidth,
    double screenHeight, {
    int gratitudeCount = 0,
  }) {
    final random = Random();

    // Define safe zones (avoid edges)
    // Use 5% to 95% to ensure flowers can appear across the full width
    final minX = screenWidth * 0.05;
    final maxX = screenWidth * 0.95;
    final minY = screenHeight * 0.67; // Bottom 1/3 starts (grass section)
    final maxY = screenHeight * 0.95; // Near bottom, leaving small margin

    // Calculate visible decor items and their bounding boxes based on new unlock logic
    // Tree (10+), Bush (15+), Bench (20+), Signboard (30+)
    final List<DecorItemPlacement> visibleDecorItems = [];
    
    if (gratitudeCount >= 10) {
      visibleDecorItems.add(decorItemPlacements[0]); // Tree
    }
    if (gratitudeCount >= 15) {
      visibleDecorItems.add(bushPlacement); // Bush
    }
    if (gratitudeCount >= 20) {
      visibleDecorItems.add(decorItemPlacements[1]); // Bench
    }
    if (gratitudeCount >= 30) {
      visibleDecorItems.add(decorItemPlacements[2]); // Signboard
    }

    // Calculate decor item bounding boxes (all decor items are on grass)
    final List<Rect> decorBounds = [];
    for (var item in visibleDecorItems) {
      // Calculate left and right positions
      // For leftPercent: left = screenWidth * leftPercent
      // For rightPercent: right = screenWidth - (screenWidth * rightPercent), then left = right - width
      final double left;
      final double right;
      if (item.leftPercent != null) {
        left = (screenWidth * item.leftPercent!).toDouble();
        right = (left + (screenWidth * item.widthPercent)).toDouble();
      } else if (item.rightPercent != null) {
        right = (screenWidth - (screenWidth * item.rightPercent!)).toDouble();
        left = (right - (screenWidth * item.widthPercent)).toDouble();
      } else {
        left = 0.0;
        right = (screenWidth * item.widthPercent).toDouble();
      }
      final bottom =
          (item.bottomPercent != null
                  ? screenHeight * item.bottomPercent!
                  : screenHeight)
              .toDouble();
      // Estimate height as 30% of width for decor items
      final height = (screenWidth * item.widthPercent * 0.3).toDouble();
      final top = (bottom - height).toDouble();

      decorBounds.add(Rect.fromLTRB(left, top, right, bottom));
    }

    // Try to find a position that doesn't overlap too much
    int attempts = 0;
    while (attempts < 100) {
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

      if (tooClose) {
        attempts++;
        continue;
      }

      // Check if position overlaps with decor items
      bool overlapsDecor = false;
      final flowerRadius = 50.0; // Approximate flower size
      final flowerPoint = Offset(x, y);

      for (var decorRect in decorBounds) {
        // Expand decor rect by flower radius to create a buffer zone
        final expandedRect = decorRect.inflate(flowerRadius * 1.5);
        if (expandedRect.contains(flowerPoint)) {
          overlapsDecor = true;
          break;
        }
      }

      if (!overlapsDecor) {
        return {'x': x, 'y': y};
      }

      // If overlaps decor, try moving to side positions
      // Try left side first (10% from left edge)
      final leftX = screenWidth * 0.1;
      final leftY = minY + random.nextDouble() * (maxY - minY);
      bool leftOverlaps = false;
      final leftPoint = Offset(leftX, leftY);
      for (var decorRect in decorBounds) {
        final expandedRect = decorRect.inflate(flowerRadius * 1.5);
        if (expandedRect.contains(leftPoint)) {
          leftOverlaps = true;
          break;
        }
      }
      if (!leftOverlaps) {
        // Check if too close to existing flowers on left
        bool leftTooClose = false;
        for (var entry in _gratitudeEntries) {
          if (entry.positionX != null && entry.positionY != null) {
            final distance = sqrt(
              pow(leftX - entry.positionX!, 2) +
                  pow(leftY - entry.positionY!, 2),
            );
            if (distance < 80) {
              leftTooClose = true;
              break;
            }
          }
        }
        if (!leftTooClose) {
          return {'x': leftX, 'y': leftY};
        }
      }

      // Try right side (10% from right edge)
      final rightX = screenWidth * 0.9;
      final rightY = minY + random.nextDouble() * (maxY - minY);
      bool rightOverlaps = false;
      final rightPoint = Offset(rightX, rightY);
      for (var decorRect in decorBounds) {
        final expandedRect = decorRect.inflate(flowerRadius * 1.5);
        if (expandedRect.contains(rightPoint)) {
          rightOverlaps = true;
          break;
        }
      }
      if (!rightOverlaps) {
        // Check if too close to existing flowers on right
        bool rightTooClose = false;
        for (var entry in _gratitudeEntries) {
          if (entry.positionX != null && entry.positionY != null) {
            final distance = sqrt(
              pow(rightX - entry.positionX!, 2) +
                  pow(rightY - entry.positionY!, 2),
            );
            if (distance < 80) {
              rightTooClose = true;
              break;
            }
          }
        }
        if (!rightTooClose) {
          return {'x': rightX, 'y': rightY};
        }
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
  /// Migrates old entries with positionX/positionY to positionIndex
  Future<void> loadGratitudeEntries(String gardenId) async {
    try {
      final query = DbServices.gratitudeEntriesQuery(gardenId: gardenId);
      final snapshot = await query.get();

      _gratitudeEntries.clear();

      // Sort entries by creation time for consistent position assignment
      final entries = snapshot.docs
          .map((doc) => GratitudeEntryModel.fromDocumentSnapshot(doc))
          .toList();
      entries.sort((a, b) {
        final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return aTime.compareTo(bTime);
      });

      // Assign position indices and migrate old entries
      for (int i = 0; i < entries.length; i++) {
        final entry = entries[i];

        // If entry has old position format but no positionIndex, migrate it
        if (entry.positionIndex == null) {
          entry.positionIndex = i.clamp(0, MAX_GARDEN_FLOWERS - 1);

          // Update entry in database with new positionIndex
          try {
            if (entry.id != null && entry.positionIndex != null) {
              await DbServices.updateGratitudeEntryPosition(
                gardenId: gardenId,
                entryId: entry.id!,
                positionIndex: entry.positionIndex!,
              );
            }
          } catch (e) {
            print('Error updating entry position: $e');
            // Continue even if update fails
          }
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

  /// Check if a new decor item should be unlocked and show unlock page
  /// Decor items unlock at 10 (Tree), 20 (Bench), 30 (Signboard) gratitude entries
  Future<void> checkAndUnlockDecor(int totalEntries) async {
    // Only show unlock page at specific milestones: 10, 20, 30
    if (totalEntries != 10 && totalEntries != 20 && totalEntries != 30) {
      return; // Not a decor unlock milestone
    }

    // Map entries to decor index: 10 -> 0 (Tree), 20 -> 1 (Bench), 30 -> 2 (Signboard)
    final decorIndex = (totalEntries ~/ 10) - 1;

    // Check if decor index is valid
    if (decorIndex < 0 || decorIndex >= decorItemPlacements.length) {
      return; // Invalid index or all decor items already unlocked
    }

    // Get the decor item to unlock
    final decorItem = decorItemPlacements[decorIndex];

    // Show unlock page
    Get.to(() => UnlockDecorPage(decorItem: decorItem, decorIndex: decorIndex));
  }
}
