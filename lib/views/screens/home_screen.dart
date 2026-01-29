import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/flower_controller.dart';
import 'package:gratitude_garden/controllers/garden_controller.dart';
import 'package:gratitude_garden/controllers/gratitude_controller.dart';
import 'package:gratitude_garden/controllers/home_controller.dart';
import 'package:gratitude_garden/controllers/settings_controller.dart';
import 'package:gratitude_garden/controllers/shared_garden_controller.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/models/garden_model.dart';
import 'package:gratitude_garden/models/streak_model.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
import 'package:gratitude_garden/utils/app_validators.dart';
import 'package:gratitude_garden/utils/decor_items.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gratitude_garden/views/screens/my_flowers_screen.dart';
import 'package:gratitude_garden/views/screens/nav_screens/profile_screen.dart';
import 'package:gratitude_garden/views/screens/nav_screens/shared_garden_screen.dart';
import 'package:gratitude_garden/views/screens/select_avatar_screen.dart';
import 'package:gratitude_garden/views/screens/streak_screen.dart';
import 'package:gratitude_garden/views/widgets/custom_button.dart';
import 'package:gratitude_garden/views/widgets/custom_text_form_field.dart';
import 'package:gratitude_garden/views/widgets/flower_selector.dart';
import 'package:gratitude_garden/views/widgets/garden_flower_widget.dart';
import 'package:gratitude_garden/views/widgets/sign_board_widget.dart';
import 'package:gratitude_garden/views/widgets/user_avatar_circle.dart';
import 'package:gratitude_garden/models/user_model.dart';
import 'package:intl/intl.dart';

// Helper getters to keep decor placement nullable fields accessible even if
// analyzer caches an older version of DecorItemPlacement.
extension _DecorAccessors on DecorItemPlacement {
  double? get bottomPercentSafe => (this as dynamic).bottomPercent as double?;
  double? get topPercentSafe => (this as dynamic).topPercent as double?;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final HomeController homeController = Get.put(HomeController());
  final GardenController gardenController = Get.put(GardenController());
  final GratitudeController gratitudeController = Get.put(
    GratitudeController(),
  );
  final FlowerController flowerController = Get.put(FlowerController());
  final AuthController authController = Get.find<AuthController>();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late AnimationController _gardenAnimationController;
  late Animation<double> _gardenFadeAnimation;

  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSub;

  @override
  void initState() {
    super.initState();
    _gardenAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _gardenFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _gardenAnimationController, curve: Curves.easeIn),
    );
    _loadGardenData();
    _initDeepLinks();
  }

  Future<void> _loadGardenData() async {
    final gardenId = authController.userModel?.myGardenId ?? '';
    if (gardenId.isNotEmpty) {
      await gardenController.loadGratitudeEntries(gardenId);
      _gardenAnimationController.forward();
    }
  }

  Future<void> _initDeepLinks() async {
    _appLinks = AppLinks();

    try {
      // Handle initial link (if the app was opened from a link)
      final Uri? initialLink = await _appLinks.getInitialLink();
      if (initialLink != null &&
          initialLink.queryParameters.containsKey('code')) {
        final code = initialLink.queryParameters['code'];
        if (code != null) {
          // Check if this initial link has already been processed
          final hasProcessed =
              await SharedGardenController.hasProcessedInitialLink(code);
          if (!hasProcessed) {
            final garden = await DbServices.getGardenByInviteCode(
              inviteCode: code,
            );
            if (garden != null && garden.ownerId != null) {
              try {
                // Check if garden is full before joining
                final currentParticipants =
                    garden.participantsList?.length ?? 0;
                if (currentParticipants >= 10) {
                  if (mounted) {
                    Get.snackbar(
                      'Garden Full! 🌸',
                      'This garden is full! Only 10 people can join a garden.',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: AppTheme.accentPink.withOpacity(0.9),
                      colorText: Colors.white,
                      borderRadius: 20.r,
                      duration: const Duration(seconds: 3),
                    );
                  }
                  return;
                }

                await SharedGardenController.joinGarden(code);
                // Mark as processed so it won't be processed again
                await SharedGardenController.markInitialLinkAsProcessed(code);
                // Get owner information
                final owner = await DbServices.getUserData(garden.ownerId!);
                // Show garden joined view after joining
                if (mounted) {
                  await Future.delayed(const Duration(milliseconds: 500));
                  if (mounted) {
                    homeController.showGardenJoinedView(owner: owner);
                  }
                }
              } catch (e) {
                if (mounted) {
                  Get.snackbar(
                    'Error',
                    e.toString().contains('full')
                        ? 'This garden is full! Only 10 people can join a garden. 🌸'
                        : 'Failed to join garden: ${e.toString()}',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppTheme.accentPink.withOpacity(0.9),
                    colorText: Colors.white,
                    borderRadius: 20.r,
                    duration: const Duration(seconds: 3),
                  );
                }
              }
            }
          }
        }
      }

      // Listen for new incoming links (when the app is already running)
      _linkSub = _appLinks.uriLinkStream.listen((Uri uri) async {
        if (uri.queryParameters.containsKey('code')) {
          final code = uri.queryParameters['code'];
          if (code != null) {
            final garden = await DbServices.getGardenByInviteCode(
              inviteCode: code,
            );
            if (garden != null && garden.ownerId != null) {
              try {
                // Check if garden is full before joining
                final currentParticipants =
                    garden.participantsList?.length ?? 0;
                if (currentParticipants >= 10) {
                  if (mounted) {
                    Get.snackbar(
                      'Garden Full! 🌸',
                      'This garden is full! Only 10 people can join a garden.',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: AppTheme.accentPink.withOpacity(0.9),
                      colorText: Colors.white,
                      borderRadius: 20.r,
                      duration: const Duration(seconds: 3),
                    );
                  }
                  return;
                }

                await SharedGardenController.joinGarden(code);
                // Get owner information
                final owner = await DbServices.getUserData(garden.ownerId!);
                // Show garden joined view after joining
                if (mounted) {
                  await Future.delayed(const Duration(milliseconds: 500));
                  if (mounted) {
                    homeController.showGardenJoinedView(owner: owner);
                  }
                }
              } catch (e) {
                if (mounted) {
                  Get.snackbar(
                    'Error',
                    e.toString().contains('full')
                        ? 'This garden is full! Only 10 people can join a garden. 🌸'
                        : 'Failed to join garden: ${e.toString()}',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppTheme.accentPink.withOpacity(0.9),
                    colorText: Colors.white,
                    borderRadius: 20.r,
                    duration: const Duration(seconds: 3),
                  );
                }
              }
            }
          }
        }
      });
    } catch (e) {
      debugPrint('Error handling deep link: $e');
    }
  }

  @override
  void dispose() {
    _gardenAnimationController.dispose();
    _linkSub?.cancel();
    super.dispose();
  }

  Future<void> _submitGratitude() async {
    if (!_formKey.currentState!.validate()) return;

    final gardenId = authController.userModel?.myGardenId ?? '';
    if (gardenId.isEmpty) {
      Get.snackbar(
        'Error',
        'Please set up your garden first!',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Check if garden is full before allowing new entry
    final garden = await DbServices.getGarden(gardenId: gardenId);
    int totalEntries = 0;
    if (garden != null) {
      totalEntries = garden.totalEntries ?? 0;
      if (totalEntries >= GardenController.MAX_GARDEN_FLOWERS) {
        Get.snackbar(
          'Garden Full! 🌸',
          'Your garden is full! You\'ve planted ${GardenController.MAX_GARDEN_FLOWERS} beautiful flowers!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppTheme.primaryGreen.withOpacity(0.9),
          colorText: Colors.white,
          borderRadius: 20.r,
          duration: const Duration(seconds: 3),
        );
        return;
      }
    }

    final selectedFlower = flowerController.selectedFlower;

    // Get position index for the new flower
    final positionIndex = gardenController.getFlowerPositionIndex(totalEntries);

    try {
      gratitudeController.isLoading = true;
      gratitudeController.update();

      final entry = GratitudeEntryModel(
        question: gratitudeController.todayQuestion,
        entry: gratitudeController.gratitudeEntryTextController.text.trim(),
        userId: authController.userModel?.uid,
        attachedFlower: selectedFlower.name,
        positionIndex: positionIndex,
      );

      final results = await Future.wait([
        _setLastGratitudeEntry(gardenId),
        DbServices.hasTodayStreak(entry.userId ?? ''),
      ]);

      final bool hasTodayStreak = results[1] as bool;

      await Future.wait([
        DbServices.addGratitudeEntry(gardenId: gardenId, entry: entry),
        if (results[0] != null)
          DbServices.updateGardenLastEntry(
            gardenId: gardenId,
            garden: results[0] as GardenModel,
          ),
        if (!hasTodayStreak)
          DbServices.addStreak(StreakModel(userId: entry.userId)),
      ]);

      // Add entry to local list
      gardenController.addGratitudeEntry(entry);

      // Get updated garden to check totalEntries for unlocks
      final updatedGarden = await DbServices.getGarden(gardenId: gardenId);
      final totalEntries = updatedGarden?.totalEntries ?? 0;

      // Clear form and get new question (pass totalEntries for sequential question)
      gratitudeController.gratitudeEntryTextController.clear();
      await gratitudeController.getNewQuestionAfterAnswer(
        totalEntries: totalEntries,
      );

      // Close form
      homeController.setGratitudeForm(false);
      gratitudeController.isLoading = false;
      gratitudeController.update();

      // Check for decor unlock first (every 10 entries)
      // This should be checked before flower unlock to show in correct order
      if (totalEntries > 0 && totalEntries % 10 == 0) {
        await gardenController.checkAndUnlockDecor(totalEntries);
        // Wait a bit before checking for flower unlock to avoid showing both at once
        await Future.delayed(const Duration(milliseconds: 500));
      }

      // Check for flower unlock based on gratitude count
      if (totalEntries > 0) {
        await flowerController.checkAndUnlockFlower(totalEntries);
      }

      // Show success and check for streak
      if (!hasTodayStreak) {
        // Get new streak count
        final streakData = await getStreakData(entry.userId ?? '');
        final newStreakCount = streakData.$1;
        homeController.openStreakView(newStreakCount);
      } else {
        // Only show snackbar if no unlock pages were shown
        if (totalEntries % 10 != 0 &&
            !flowerController.gratitudeUnlockThresholds.contains(
              totalEntries,
            )) {
          Get.snackbar(
            '🌟 Success!',
            'Your gratitude flower has been planted! 🌸',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppTheme.primaryGreen.withOpacity(0.9),
            colorText: Colors.white,
            borderRadius: 20.r,
            duration: const Duration(seconds: 2),
          );
        }
      }
    } catch (e) {
      gratitudeController.isLoading = false;
      gratitudeController.update();
      Get.snackbar(
        'Error',
        'Failed to submit gratitude entry: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _submitGratitudeForFriendsGarden() async {
    if (!_formKey.currentState!.validate()) return;

    final gardenId = homeController.friendsGardenId ?? '';
    if (gardenId.isEmpty) {
      Get.snackbar(
        'Error',
        'Garden ID is missing!',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Check if garden is full before allowing new entry
    final garden = await DbServices.getGarden(gardenId: gardenId);
    int totalEntries = 0;
    if (garden != null) {
      totalEntries = garden.totalEntries ?? 0;
      if (totalEntries >= GardenController.MAX_GARDEN_FLOWERS) {
        Get.snackbar(
          'Garden Full! 🌸',
          'This garden is full! It has ${GardenController.MAX_GARDEN_FLOWERS} beautiful flowers!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppTheme.primaryGreen.withOpacity(0.9),
          colorText: Colors.white,
          borderRadius: 20.r,
          duration: const Duration(seconds: 3),
        );
        return;
      }
    }

    final selectedFlower = flowerController.selectedFlower;

    // Get position index for the new flower
    final positionIndex = gardenController.getFlowerPositionIndex(totalEntries);

    try {
      gratitudeController.isLoading = true;
      gratitudeController.update();

      final entry = GratitudeEntryModel(
        question: gratitudeController.todayQuestion,
        entry: gratitudeController.gratitudeEntryTextController.text.trim(),
        userId: authController.userModel?.uid,
        attachedFlower: selectedFlower.name,
        positionIndex: positionIndex,
      );

      final results = await Future.wait([
        _setLastGratitudeEntry(gardenId),
        DbServices.hasTodayStreak(entry.userId ?? ''),
      ]);

      final bool hasTodayStreak = results[1] as bool;

      await Future.wait([
        DbServices.addGratitudeEntry(gardenId: gardenId, entry: entry),
        if (results[0] != null)
          DbServices.updateGardenLastEntry(
            gardenId: gardenId,
            garden: results[0] as GardenModel,
          ),
        if (!hasTodayStreak)
          DbServices.addStreak(StreakModel(userId: entry.userId)),
      ]);

      // Get user's own garden to check totalEntries for unlocks
      final userGardenId = authController.userModel?.myGardenId;
      if (userGardenId != null) {
        final userGarden = await DbServices.getGarden(gardenId: userGardenId);
        final totalEntries = userGarden?.totalEntries ?? 0;

        // Clear form and get new question (pass totalEntries for sequential question)
        gratitudeController.gratitudeEntryTextController.clear();
        await gratitudeController.getNewQuestionAfterAnswer(
          totalEntries: totalEntries,
        );

        // Close form
        homeController.setGratitudeFormForFriendsGarden(false);
        gratitudeController.isLoading = false;
        gratitudeController.update();

        // Check for decor unlock at milestones: 10 (Tree), 20 (Bench), 30 (Signboard)
        if (totalEntries == 10 || totalEntries == 20 || totalEntries == 30) {
          await gardenController.checkAndUnlockDecor(totalEntries);
          // Wait a bit before checking for flower unlock to avoid showing both at once
          await Future.delayed(const Duration(milliseconds: 500));
        }

        // Check for flower unlock based on gratitude count in user's own garden
        if (totalEntries > 0) {
          await flowerController.checkAndUnlockFlower(totalEntries);
        }

        // Show success and check for streak
        if (!hasTodayStreak) {
          // Get new streak count
          final streakData = await getStreakData(entry.userId ?? '');
          final newStreakCount = streakData.$1;
          homeController.openStreakView(newStreakCount);
        } else {
          // Only show snackbar if no unlock pages were shown
          if (totalEntries % 10 != 0 &&
              !flowerController.gratitudeUnlockThresholds.contains(
                totalEntries,
              )) {
            Get.snackbar(
              '🌟 Success!',
              'Your gratitude flower has been planted in the shared garden! 🌸',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: AppTheme.primaryGreen.withOpacity(0.9),
              colorText: Colors.white,
              borderRadius: 20.r,
              duration: const Duration(seconds: 2),
            );
          }
        }
      } else {
        // Clear form and get new question
        // Try to get totalEntries from shared garden, otherwise it will default
        final sharedGarden = await DbServices.getGarden(gardenId: gardenId);
        final totalEntries = sharedGarden?.totalEntries ?? 0;
        gratitudeController.gratitudeEntryTextController.clear();
        await gratitudeController.getNewQuestionAfterAnswer(
          totalEntries: totalEntries,
        );

        // Close form
        homeController.setGratitudeFormForFriendsGarden(false);
        gratitudeController.isLoading = false;
        gratitudeController.update();

        // Show success
        if (!hasTodayStreak) {
          // Get new streak count
          final streakData = await getStreakData(entry.userId ?? '');
          final newStreakCount = streakData.$1;
          homeController.openStreakView(newStreakCount);
        } else {
          Get.snackbar(
            '🌟 Success!',
            'Your gratitude flower has been planted in the shared garden! 🌸',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppTheme.primaryGreen.withOpacity(0.9),
            colorText: Colors.white,
            borderRadius: 20.r,
            duration: const Duration(seconds: 2),
          );
        }
      }
    } catch (e) {
      gratitudeController.isLoading = false;
      gratitudeController.update();
      Get.snackbar(
        'Error',
        'Failed to submit gratitude entry: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<GardenModel?> _setLastGratitudeEntry(String gardenId) async {
    try {
      final gardenModel = await DbServices.getGarden(gardenId: gardenId);
      if (gardenModel != null) {
        final myUserId = authController.userModel?.uid ?? '';
        final indexInParticipantsList =
            gardenModel.participantsList?.indexOf(myUserId) ?? 0;
        final nextTurnUserId = gardenModel.participantsList?.last == myUserId
            ? gardenModel.participantsList?.first
            : gardenModel.participantsList?[indexInParticipantsList + 1];
        final user = await DbServices.getUserData(nextTurnUserId ?? '');
        gardenModel.gratitudeTurn = nextTurnUserId;
        gardenModel.gratitudeTurnName = user?.displayName;
        gardenModel.lastEntryBy = myUserId;
        gardenModel.lastEntryAt = Timestamp.now();
      }
      return gardenModel;
    } catch (e) {
      return null;
    }
  }

  String _formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 7) {
      // Show absolute date if more than 7 days ago
      return DateFormat('MMM dd, yyyy').format(dateTime);
    } else if (difference.inDays > 0) {
      final days = difference.inDays;
      return '$days day${days == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      final hours = difference.inHours;
      return '$hours hour${hours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      final minutes = difference.inMinutes;
      return '$minutes minute${minutes == 1 ? '' : 's'} ago';
    } else {
      return 'Just now';
    }
  }

  bool _isFlowerUnlocked(String? flowerName) {
    if (flowerName == null) return false;
    final flowerIndex = FlowerController.allFlowers.indexWhere(
      (f) => f.name == flowerName,
    );
    if (flowerIndex == -1) return false;
    final unlockedIds = authController.userModel?.unlockedFlowers ?? [];
    return unlockedIds.contains(flowerIndex.toString());
  }

  void _showGratitudeEntryDetails(GratitudeEntryModel entry) {
    final isCurrentUser = entry.userId == authController.userModel?.uid;
    final flower =
        FlowerController.getFlowerByName(entry.attachedFlower) ??
        FlowerController.allFlowers.first;
    final isUnlocked = _isFlowerUnlocked(flower.name);

    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: AppTheme.accentBlue,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(32.r),
            topRight: Radius.circular(32.r),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 24.r,
              spreadRadius: 4.r,
            ),
          ],
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Content
              SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Spacer for close button
                    SizedBox(height: 70.h),
                    // Header section
                    Row(
                      children: [
                        Container(
                          // padding: EdgeInsets.all(5.r),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceWhite.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                          child: Image.asset(
                            flower.lockedImageUrl ?? '',
                            width: 60.w,
                            height: 60.h,
                          ),
                          // Text('💭', style: TextStyle(fontSize: 32.sp)),
                        ),

                        SizedBox(width: 16.w),
                        Expanded(
                          child: Text(
                            entry.entry ?? '',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),

                    // Planted by info
                    FutureBuilder<UserModel?>(
                      future: isCurrentUser
                          ? Future.value(authController.userModel)
                          : DbServices.getUserData(entry.userId ?? ''),
                      builder: (context, snapshot) {
                        final user = snapshot.data;
                        final displayName = user?.displayName ?? 'Someone';
                        final timeText = entry.createdAt != null
                            ? _formatRelativeTime(entry.createdAt!.toDate())
                            : 'recently';

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (!isCurrentUser && user != null) ...[
                              UserAvatar(userModel: user, radius: 28.r),
                              SizedBox(width: 16.w),
                            ],
                            Expanded(
                              child: Text(
                                isCurrentUser
                                    ? 'You planted this flower $timeText'
                                    : '$displayName planted this flower $timeText',
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.3,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    // See real flower button (if unlocked)
                    if (isUnlocked) ...[
                      SizedBox(height: 24.h),
                      CustomButton(
                        buttonText: 'Want to See Real Flower?',
                        buttonColor: AppTheme.secondaryYellow,
                        onTap: () {
                          Get.back();
                          _showFlowerDetails(flower);
                        },
                      ),
                    ],
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
              // Close button at top right
              Positioned(
                top: 20.h,
                right: 20.w,
                child: GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceWhite,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 12.r,
                          spreadRadius: 2.r,
                        ),
                      ],
                    ),
                    padding: EdgeInsets.all(12.r),
                    child: Icon(
                      Icons.close,
                      color: AppTheme.accentBlue,
                      size: 28.r,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      enableDrag: true,
      enterBottomSheetDuration: const Duration(milliseconds: 300),
      exitBottomSheetDuration: const Duration(milliseconds: 250),
      barrierColor: Colors.black.withOpacity(0.5),
    );
  }

  void _showFlowerDetails(FlowerModel flower) {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: AppTheme.accentPurple,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(32.r),
            topRight: Radius.circular(32.r),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 24.r,
              spreadRadius: 4.r,
            ),
          ],
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Content
              SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Spacer for close button
                    SizedBox(height: 70.h),
                    // Flower Image
                    Container(
                      padding: EdgeInsets.all(16.r),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceWhite,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 20.r,
                            spreadRadius: 5.r,
                          ),
                        ],
                      ),
                      child: flower.imageUrl != null
                          ? ClipOval(
                              child: Image.asset(
                                flower.imageUrl!,
                                width: 200.w,
                                height: 200.w,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 200.w,
                                    height: 200.w,
                                    color: AppTheme.backgroundGreen,
                                    child: Icon(
                                      Icons.local_florist,
                                      size: 100.r,
                                      color: AppTheme.primaryGreen,
                                    ),
                                  );
                                },
                              ),
                            )
                          : Container(
                              width: 200.w,
                              height: 200.w,
                              color: AppTheme.backgroundGreen,
                              child: Icon(
                                Icons.local_florist,
                                size: 100.r,
                                color: AppTheme.primaryGreen,
                              ),
                            ),
                    ),
                    SizedBox(height: 32.h),
                    // Flower Name
                    Text(
                      '${flower.name} Flower',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 28.sp,
                            letterSpacing: 0.5,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 24.h),
                    // Flower Description
                    Container(
                      padding: EdgeInsets.all(20.r),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceWhite.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Row(
                          //   children: [
                          //     // Text('🌺', style: TextStyle(fontSize: 28.sp)),
                          //     // SizedBox(width: 12.w),
                          //     Expanded(
                          //       child: Text(
                          //         'About This Flower',
                          //         style: Theme.of(context).textTheme.titleLarge
                          //             ?.copyWith(
                          //               color: Colors.white,
                          //               fontWeight: FontWeight.w700,
                          //               fontSize: 22.sp,
                          //               letterSpacing: 0.5,
                          //             ),
                          //       ),
                          //     ),
                          //   ],
                          // ),
                          // SizedBox(height: 16.h),
                          Text(
                            'Do you know ${flower.description}',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontSize: 18.sp,
                                  height: 1.6,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.3,
                                ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
              // Close button at top right
              Positioned(
                top: 20.h,
                right: 20.w,
                child: GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceWhite,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 12.r,
                          spreadRadius: 2.r,
                        ),
                      ],
                    ),
                    padding: EdgeInsets.all(12.r),
                    child: Icon(
                      Icons.close,
                      color: AppTheme.accentPurple,
                      size: 28.r,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      enableDrag: true,
      enterBottomSheetDuration: const Duration(milliseconds: 600),
      exitBottomSheetDuration: const Duration(milliseconds: 500),
      barrierColor: Colors.black.withOpacity(0.5),
    );
  }

  Widget _buildDecorLayer(int gratitudeCount) {
    final size = MediaQuery.of(context).size;
    final List<Widget> decorWidgets = [];

    // Tree: appears at 10 entries, upgrades at 15 and 20
    if (gratitudeCount >= 10) {
      String treeAssetPath;
      if (gratitudeCount >= 20) {
        treeAssetPath = AppImages.decorTreeStage3;
      } else if (gratitudeCount >= 15) {
        treeAssetPath = AppImages.decorTreeStage2;
      } else {
        treeAssetPath = AppImages.decorTreeStage1;
      }

      final treeItem = decorItemPlacements[0]; // Tree is first item
      final treeRight = treeItem.rightPercent != null
          ? size.width * treeItem.rightPercent!
          : null;
      final treeBottom = treeItem.bottomPercentSafe != null
          ? size.height * treeItem.bottomPercentSafe!
          : null;

      decorWidgets.add(
        Positioned(
          right: treeRight,
          bottom: treeBottom,
          child: Image.asset(
            treeAssetPath,
            width: size.width * treeItem.widthPercent,
            fit: BoxFit.contain,
          ),
        ),
      );

      // Apples: appear progressively on tree stage 3 (silently, no notification)
      // Total of 10 apples by entry 30, appearing in groups of 2-3
      // Progression: 3 apples at 22, 3 more at 24 (total 6), 2 more at 26 (total 8), 2 more at 28 (total 10)
      if (gratitudeCount >= 20) {
        // Calculate tree position and dimensions for relative apple positioning
        final treeWidth = size.width * treeItem.widthPercent;
        final treeHeight = treeWidth * 1.2; // Approximate tree height ratio

        // Apple size (reduced - smaller than before, responsive)
        final appleSize =
            treeWidth * 0.10; // Apples are 10% of tree width (reduced from 15%)

        // Get tree's right position (distance from right edge)
        final treeRightPos =
            treeRight ?? size.width * (treeItem.rightPercent ?? 0);

        // Define 10 apple positions distributed across the tree canopy (green leaves area)
        // Each position has: [rightOffset, bottomOffset, appleImage]
        // Positions are relative to tree's right edge and bottom
        // Apples are positioned on the green canopy, avoiding the trunk/stem (center bottom) and transparent edges
        final List<Map<String, dynamic>> applePositions = [
          // First group (3 apples at 22 entries) - Upper canopy area
          {
            'right': 0.15,
            'bottom': 0.58,
            'image': AppImages.decorApple1,
          }, // Upper right
          {
            'right': 0.55,
            'bottom': 0.60,
            'image': AppImages.decorApple1,
          }, // Middel left
          {
            'right': 0.68,
            'bottom': 0.35,
            'image': AppImages.decorApple2,
          }, // Lower left
          // Second group (3 apples at 24 entries) - Middle-upper canopy
          {
            'right': 0.43,
            'bottom': 0.45,
            'image': AppImages.decorApple3,
          }, // Lower center
          {
            'right': 0.20,
            'bottom': 0.51,
            'image': AppImages.decorApple2,
          }, // right
          {
            'right': 0.32,
            'bottom': 0.62,
            'image': AppImages.decorApple1,
          }, // Middle right
          // Third group (2 apples at 26 entries) - Middle-lower canopy
          {
            'right': 0.79,
            'bottom': 0.46,
            'image': AppImages.decorApple1,
          }, // Middle left
          {
            'right': 0.68,
            'bottom': 0.65,
            'image': AppImages.decorApple2,
          }, // Upper left
          // Fourth group (2 apples at 28 entries) - Lower canopy (above trunk area)
          {
            'right': 0.42,
            'bottom': 0.72,
            'image': AppImages.decorApple3,
          }, // Upper center
          {
            'right': 0.18,
            'bottom': 0.35,
            'image': AppImages.decorApple3,
          }, // Lower right
        ];

        // Determine how many apples to show based on entry count
        int applesToShow = 0;
        if (gratitudeCount >= 28) {
          applesToShow = 10; // All 10 apples
        } else if (gratitudeCount >= 26) {
          applesToShow = 8; // 8 apples
        } else if (gratitudeCount >= 24) {
          applesToShow = 6; // 6 apples
        } else if (gratitudeCount >= 22) {
          applesToShow = 3; // 3 apples
        }

        // Add apples to the decor layer
        for (int i = 0; i < applesToShow && i < applePositions.length; i++) {
          final applePos = applePositions[i];
          decorWidgets.add(
            Positioned(
              right: treeRightPos + treeWidth * applePos['right'],
              bottom: (treeBottom ?? 0) + treeHeight * applePos['bottom'],
              child: Image.asset(
                applePos['image'],
                width: appleSize,
                fit: BoxFit.contain,
              ),
            ),
          );
        }
      }
    }

    // Bush: appears silently at 15 entries (when tree reaches stage 2)
    if (gratitudeCount >= 15) {
      final bushLeft = bushPlacement.leftPercent != null
          ? size.width * bushPlacement.leftPercent!
          : null;
      final bushBottom = bushPlacement.bottomPercentSafe != null
          ? size.height * bushPlacement.bottomPercentSafe!
          : null;

      final bushWidth = size.width * bushPlacement.widthPercent;
      final bushHeight = bushWidth * 0.6; // approximate height ratio

      // Add bush image
      decorWidgets.add(
        Positioned(
          left: bushLeft,
          bottom: bushBottom,
          child: Image.asset(
            bushPlacement.assetPath,
            width: bushWidth,
            fit: BoxFit.contain,
          ),
        ),
      );

      // Butterflies: appear progressively on the bush between 15 and 30 entries
      // Positions are relative offsets inside the bush image
      final bushLeftPos =
          bushLeft ?? size.width * (bushPlacement.leftPercent ?? 0);
      final bushBottomPos =
          bushBottom ?? size.height * (bushPlacement.bottomPercent ?? 0);

      final butterflySize =
          bushWidth * 0.28; // Increased from 0.24 (about 17% larger)

      final List<Map<String, dynamic>> butterflyPositions = [
        {
          'left': 0.20,
          'bottom': 1.0,
          'image': AppImages.decorButterfly6,
        }, // Adjusted left from 0.22
        {
          'left': 0.72,
          'bottom': 0.9,
          'image': AppImages.decorButterfly5,
        }, // Adjusted left from 0.74
        {
          'left': 0.03,
          'bottom': 0.45,
          'image': AppImages.decorButterfly4,
        }, // Adjusted left from 0.05
        {
          'left': 0.38,
          'bottom': 0.52,
          'image': AppImages.decorButterfly2,
        }, // Adjusted left from 0.40
        {
          'left': 0.73,
          'bottom': 0.41,
          'image': AppImages.decorButterfly3,
        }, // Adjusted left from 0.75
        {
          'left': 0.49,
          'bottom': 0.2,
          'image': AppImages.decorButterfly1,
        }, // Adjusted left from 0.51
      ];

      // Determine how many butterflies to show (smooth progression from 15→30 -> 0→6)
      int butterfliesToShow = 0;
      if (gratitudeCount >= 15) {
        final progress = (gratitudeCount - 15) / (30 - 15);
        butterfliesToShow = (progress * butterflyPositions.length)
            .round()
            .clamp(0, butterflyPositions.length);
      }

      for (
        int i = 0;
        i < butterfliesToShow && i < butterflyPositions.length;
        i++
      ) {
        final pos = butterflyPositions[i];
        decorWidgets.add(
          Positioned(
            left: bushLeftPos + bushWidth * pos['left'],
            bottom: (bushBottomPos) + bushHeight * pos['bottom'],
            child: Image.asset(
              pos['image'],
              width: butterflySize,
              fit: BoxFit.contain,
            ),
          ),
        );
      }
    }

    // Bench: appears at 20 entries
    if (gratitudeCount >= 20) {
      final benchItem = decorItemPlacements[1]; // Bench is second item
      final benchRight = benchItem.rightPercent != null
          ? size.width * benchItem.rightPercent!
          : null;
      final benchBottom = benchItem.bottomPercentSafe != null
          ? size.height * benchItem.bottomPercentSafe!
          : null;

      decorWidgets.add(
        Positioned(
          right: benchRight,
          bottom: benchBottom,
          child: Image.asset(
            benchItem.assetPath,
            width: size.width * benchItem.widthPercent,
            fit: BoxFit.contain,
          ),
        ),
      );
    }

    // Sign Board: appears at 30 entries
    if (gratitudeCount >= 30) {
      final signBoardItem = decorItemPlacements[2]; // Signboard is third item
      final signBoardLeft = signBoardItem.leftPercent != null
          ? size.width * signBoardItem.leftPercent!
          : null;
      final signBoardBottom = signBoardItem.bottomPercentSafe != null
          ? size.height * signBoardItem.bottomPercentSafe!
          : null;

      decorWidgets.add(
        Positioned(
          left: signBoardLeft,
          bottom: signBoardBottom,
          child: SignBoardWidget(
            width: size.width * signBoardItem.widthPercent,
            userName: authController.userModel?.displayName,
          ),
        ),
      );
    }

    if (decorWidgets.isEmpty) return const SizedBox.shrink();

    return IgnorePointer(ignoring: true, child: Stack(children: decorWidgets));
  }

  Widget _buildGardenBackground() {
    final isGardenViewMode = homeController.isGardenViewMode;

    return Stack(
      children: [
        // Garden base image
        Positioned.fill(
          child: Image.asset(
            AppImages.garden,
            fit: BoxFit.fill,
            errorBuilder: (context, error, stackTrace) {
              return Container(color: AppTheme.primaryGreen.withOpacity(0.3));
            },
          ),
        ),
        // Flowers overlay - only clickable in garden view mode
        GetBuilder<GardenController>(
          builder: (controller) {
            final entryCount = controller.gratitudeEntries.length;
            final decorLayer = _buildDecorLayer(entryCount);

            return Positioned.fill(
              child: FadeTransition(
                opacity: _gardenFadeAnimation,
                child: Stack(
                  children: [
                    decorLayer,
                    ...controller.gratitudeEntries.map((entry) {
                      return GardenFlowerWidget(
                        entry: entry,
                        onTap: isGardenViewMode
                            ? () => _showGratitudeEntryDetails(entry)
                            : null, // Not clickable when foreground UI is visible
                      );
                    }).toList(),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFriendGardenView() {
    return GetBuilder<HomeController>(
      builder: (homeController) {
        final isFriendGardenViewMode = homeController.showFriendGarden;
        final friendGardenId = homeController.friendGardenId;

        if (friendGardenId == null || friendGardenId.isEmpty) {
          return Container(
            color: AppTheme.primaryGreen.withOpacity(0.3),
            child: Center(
              child: Text(
                'No garden selected',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: Colors.white),
              ),
            ),
          );
        }

        return Stack(
          children: [
            // Garden base image
            Positioned.fill(
              child: Image.asset(
                AppImages.garden,
                fit: BoxFit.fill,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: AppTheme.primaryGreen.withOpacity(0.3),
                  );
                },
              ),
            ),
            // Flowers overlay - fetch entries for friend's garden
            StreamBuilder<QuerySnapshot>(
              stream: DbServices.gratitudeEntriesQuery(
                gardenId: friendGardenId,
              ).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Container();
                }

                if (snapshot.hasError) {
                  return Container();
                }

                if (!snapshot.hasData || snapshot.data == null) {
                  return Container();
                }

                final entries = snapshot.data!.docs.map((doc) {
                  return GratitudeEntryModel.fromDocumentSnapshot(doc);
                }).toList();
                final entryCount = entries.length;
                final decorLayer = _buildDecorLayer(entryCount);

                return Positioned.fill(
                  child: FadeTransition(
                    opacity: _gardenFadeAnimation,
                    child: Stack(
                      children: [
                        decorLayer,
                        ...entries.map((entry) {
                          return GardenFlowerWidget(
                            entry: entry,
                            onTap: isFriendGardenViewMode
                                ? () => _showGratitudeEntryDetails(entry)
                                : null,
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                );
              },
            ),
            // Close button
            Positioned(
              top: 20.h,
              right: 20.w,
              child: SafeArea(
                child: GestureDetector(
                  onTap: () => homeController.toggleFriendGardenViewMode(null),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceWhite,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 12.r,
                          spreadRadius: 2.r,
                        ),
                      ],
                    ),
                    padding: EdgeInsets.all(12.r),
                    child: Icon(
                      Icons.close,
                      color: AppTheme.secondaryOrange,
                      size: 28.r,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildForegroundUI() {
    if (homeController.isGardenJoinedViewShown) {
      return _buildGardenJoinedView();
    }

    if (homeController.isGardenViewMode) {
      return _buildGardenViewMode();
    }

    if (homeController.showNewFlowerUnlockedView) {
      return _buildNewFlowerUnlockedView();
    }

    if (homeController.showStreakView) {
      return _buildStreakView();
    }

    if (homeController.showGratitudeForm) {
      return _buildGratitudeForm();
    }

    if (homeController.showGratitudeFormForFriendsGarden) {
      return _buildGratitudeFormForFriendsGarden();
    }

    if (homeController.showSharedGarden) {
      return _buildSharedGardenScreen();
    }

    if (homeController.showMyFlowers) {
      return _buildMyFlowersScreen();
    }

    if (homeController.showEditAvatar) {
      return _buildEditAvatar();
    }

    if (homeController.showProfile) {
      return _buildProfileScreen();
    }

    return _buildMainMenu();
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String emoji,
    required String title,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    final backgroundColor = gradientColors.first;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(28.r),
          boxShadow: [
            // Main shadow - tighter and more defined for individual card elevation
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 6.r,
              spreadRadius: 0.r, // No spread for tighter shadow
              offset: Offset(0, 8.h), // More offset for better elevation
            ),
            // Subtle colored glow for depth
            BoxShadow(
              color: backgroundColor.withOpacity(0.3),
              blurRadius: 12.r,
              spreadRadius: -2.r, // Negative spread to contain shadow
              offset: Offset(0, 6.h),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Small emoji
              Text(emoji, style: TextStyle(fontSize: 40.sp)),
              SizedBox(width: 20.w),
              // Prominent text content
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 28.sp,
                    letterSpacing: 0.5,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.left,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMyFlowersCard(BuildContext context) {
    final unlockedCount =
        authController.userModel?.unlockedFlowers?.length ?? 0;
    final totalFlowers = FlowerController.allFlowers.length;
    final progress = totalFlowers > 0 ? unlockedCount / totalFlowers : 0.0;
    final backgroundColor = AppTheme.accentPurple;

    return GestureDetector(
      onTap: () async {
        // final streakData = await getStreakData(
        //   authController.userModel?.uid ?? '',
        // );
        // Get.to(() => MyFlowersScreen(streak: streakData.$1));
        homeController.toggleShowMyFlowers();
      },
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(28.r),
          boxShadow: [
            // Main shadow - tighter and more defined for individual card elevation
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 16.r,
              spreadRadius: 0.r, // No spread for tighter shadow
              offset: Offset(0, 8.h), // More offset for better elevation
            ),
            // Subtle colored glow for depth
            BoxShadow(
              color: backgroundColor.withOpacity(0.3),
              blurRadius: 12.r,
              spreadRadius: -2.r, // Negative spread to contain shadow
              offset: Offset(0, 6.h),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Small emoji
              Text('🌸', style: TextStyle(fontSize: 40.sp)),
              SizedBox(width: 20.w),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Prominent title
                    Text(
                      'My Flowers',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 28.sp,
                        letterSpacing: 0.5,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.left,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 6.h),
                    // Flower count
                    Text(
                      '$unlockedCount / $totalFlowers',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 20.sp,
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.left,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 6.h),
                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6.r),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6.h,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainMenu() {
    return Container(
      // color: Colors.red,
      padding: EdgeInsets.fromLTRB(20.w, 20.w, 20.w, 0),
      child: SafeArea(
        child: Column(
          children: [
            // Top row with streak count and toggle buttons
            _buildTopRow(context),
            SizedBox(height: 24.h),
            // List of menu cards
            Expanded(
              child: ListView(
                children: [
                  // Answer Question Card
                  Padding(
                    padding: EdgeInsets.only(bottom: 16.h),
                    child: _buildMenuCard(
                      context,
                      emoji: '💭',
                      title: 'What are you grateful for?',
                      gradientColors: [
                        AppTheme.accentBlue,
                        AppTheme.accentBlueLight,
                      ],
                      onTap: () async {
                        homeController.setGratitudeForm(true);
                        // Update question based on current total entries when form opens
                        final authController = Get.find<AuthController>();
                        final userGardenId =
                            authController.userModel?.myGardenId;
                        if (userGardenId != null) {
                          final garden = await DbServices.getGarden(
                            gardenId: userGardenId,
                          );
                          final totalEntries = garden?.totalEntries ?? 0;
                          await gratitudeController.getTodayQuestion(
                            totalEntries: totalEntries,
                          );
                        }
                      },
                    ),
                  ),
                  // View Garden Card
                  Padding(
                    padding: EdgeInsets.only(bottom: 16.h),
                    child: _buildMenuCard(
                      context,
                      emoji: '🌳',
                      title: 'View My Garden',
                      gradientColors: [
                        AppTheme.primaryGreen,
                        AppTheme.primaryGreenLight,
                      ],
                      // onTap: () => DbServices.populateGratitudeQuestions(),
                      onTap: () => homeController.toggleGardenViewMode(),
                    ),
                  ),
                  // Shared Garden Card
                  Padding(
                    padding: EdgeInsets.only(bottom: 16.h),
                    child: _buildMenuCard(
                      context,
                      emoji: '🤝',
                      title: 'Shared Gardens',
                      gradientColors: [
                        AppTheme.secondaryOrange,
                        AppTheme.secondaryYellow,
                      ],
                      onTap: () => homeController.toggleShowSharedGarden(),
                    ),
                  ),
                  // My Flowers Card
                  Padding(
                    padding: EdgeInsets.only(bottom: 16.h),
                    child: _buildMyFlowersCard(context),
                  ),
                  // Profile Card
                  Padding(
                    padding: EdgeInsets.only(bottom: 16.h),
                    child: _buildMenuCard(
                      context,
                      emoji: '👤',
                      title: 'My Profile',
                      gradientColors: [
                        AppTheme.accentPink,
                        AppTheme.accentPurple,
                      ],
                      onTap: () => homeController.toggleShowProfile(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Streak counter
        FutureBuilder<(int, List<bool>)>(
          future: getStreakData(authController.userModel?.uid ?? ''),
          builder: (context, snapshot) {
            final streak = snapshot.data?.$1 ?? 0;
            return GestureDetector(
              // onTap: () => homeController.openNewFlowerUnlockedView(1),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.secondaryYellow,
                      AppTheme.secondaryOrange,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.secondaryYellow.withOpacity(0.4),
                      blurRadius: 8.r,
                      spreadRadius: 1.r,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('🔥', style: TextStyle(fontSize: 20.sp)),
                    SizedBox(width: 6.w),
                    Text(
                      '$streak Day Streak!',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14.sp,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        // Toggle buttons
        GetBuilder<SettingsController>(
          builder: (settingsController) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Music toggle
                GestureDetector(
                  onTap: () => settingsController.toggleMusic(
                    !settingsController.isMusicEnabled,
                  ),
                  child: Container(
                    padding: EdgeInsets.all(10.r),
                    decoration: BoxDecoration(
                      color: settingsController.isMusicEnabled
                          ? AppTheme.primaryGreen
                          : AppTheme.primaryGreen.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      settingsController.isMusicEnabled
                          ? Icons.music_note
                          : Icons.music_off,
                      color: Colors.white,
                      size: 24.r,
                    ),
                  ),
                ),
                // SizedBox(width: 12.w),
                // // Sound effects toggle
                // GestureDetector(
                //   onTap: () => settingsController.toggleSoundEffects(
                //     !settingsController.isSoundEffectsEnabled,
                //   ),
                //   child: Container(
                //     padding: EdgeInsets.all(10.r),
                //     decoration: BoxDecoration(
                //       color: settingsController.isSoundEffectsEnabled
                //           ? AppTheme.accentBlue
                //           : AppTheme.accentBlue.withOpacity(0.7),
                //       borderRadius: BorderRadius.circular(12.r),
                //     ),
                //     child: Icon(
                //       settingsController.isSoundEffectsEnabled
                //           ? Icons.volume_up
                //           : Icons.volume_off,
                //       color: Colors.white,
                //       size: 24.r,
                //     ),
                //   ),
                // ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildGratitudeForm() {
    return Container(
      color: AppTheme.textDark.withOpacity(0.6),
      height: double.infinity,
      child: SafeArea(
        child: Stack(
          children: [
            // Full screen scrollable form content
            SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Spacer for cross button
                    SizedBox(height: 60.h),
                    // Question section
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12.r),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceWhite.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                          child: Text('💭', style: TextStyle(fontSize: 32.sp)),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Text(
                            'Today\'s Question',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    GetBuilder<GratitudeController>(
                      builder: (controller) {
                        return Text(
                          controller.todayQuestion,

                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontSize: 20.sp,
                                letterSpacing: 0.5,
                                height: 1.5,
                                fontWeight: FontWeight.w600,
                              ),
                        );
                      },
                    ),
                    SizedBox(height: 24.h),

                    CustomTextFormField(
                      controller:
                          gratitudeController.gratitudeEntryTextController,
                      validator: (value) =>
                          AppValidators.validateNotEmpty(value, 'Entry'),
                      hintText: 'Type your answer here... 🌟',
                      minLines: 4,
                      fillColor: AppTheme.surfaceWhite,
                      borderColor: AppTheme.surfaceWhite,
                    ),
                    SizedBox(height: 24.h),
                    // Flower selector
                    GetBuilder<FlowerController>(
                      builder: (flowerController) {
                        return FlowerSelector(
                          onFlowerSelected: (flower) {
                            flowerController.selectFlower(flower);
                          },
                          selectedFlower: flowerController.selectedFlower,
                        );
                      },
                    ),
                    SizedBox(height: 24.h),
                    // Submit button
                    GetBuilder<GratitudeController>(
                      builder: (controller) {
                        return CustomButton(
                          buttonText: 'Plant My Flower',
                          isLoading: controller.isLoading,
                          onTap: _submitGratitude,
                          buttonColor: AppTheme.accentBlue,
                        );
                      },
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
            // Prominent cross button on top
            Positioned(
              top: 16.h,
              right: 20.w,
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.surfaceWhite,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 12.r,
                      spreadRadius: 2.r,
                    ),
                  ],
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.close,
                    size: 32.r,
                    color: AppTheme.accentBlue,
                  ),
                  onPressed: () => homeController.setGratitudeForm(false),
                  padding: EdgeInsets.all(12.r),
                  constraints: BoxConstraints(minWidth: 56.w, minHeight: 56.h),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGratitudeFormForFriendsGarden() {
    return Container(
      color: AppTheme.textDark.withOpacity(0.6),
      height: double.infinity,
      child: SafeArea(
        child: Stack(
          children: [
            // Full screen scrollable form content
            SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Spacer for cross button
                    SizedBox(height: 60.h),
                    // Question section
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12.r),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceWhite.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                          child: Text('💭', style: TextStyle(fontSize: 32.sp)),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Text(
                            'Today\'s Question',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    GetBuilder<GratitudeController>(
                      builder: (controller) {
                        return Text(
                          controller.todayQuestion,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontSize: 20.sp,
                                letterSpacing: 0.5,
                                height: 1.5,
                                fontWeight: FontWeight.w600,
                              ),
                        );
                      },
                    ),
                    SizedBox(height: 24.h),

                    CustomTextFormField(
                      controller:
                          gratitudeController.gratitudeEntryTextController,
                      validator: (value) =>
                          AppValidators.validateNotEmpty(value, 'Entry'),
                      hintText: 'Type your answer here... 🌟',
                      minLines: 4,
                      fillColor: AppTheme.surfaceWhite,
                      borderColor: AppTheme.surfaceWhite,
                    ),
                    SizedBox(height: 24.h),
                    // Flower selector
                    GetBuilder<FlowerController>(
                      builder: (flowerController) {
                        return FlowerSelector(
                          onFlowerSelected: (flower) {
                            flowerController.selectFlower(flower);
                          },
                          selectedFlower: flowerController.selectedFlower,
                        );
                      },
                    ),
                    SizedBox(height: 24.h),
                    // Submit button
                    GetBuilder<GratitudeController>(
                      builder: (controller) {
                        return CustomButton(
                          buttonText: 'Plant My Flower',
                          isLoading: controller.isLoading,
                          onTap: _submitGratitudeForFriendsGarden,
                          buttonColor: AppTheme.accentBlue,
                        );
                      },
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
            // Prominent cross button on top
            Positioned(
              top: 16.h,
              right: 20.w,
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.surfaceWhite,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 12.r,
                      spreadRadius: 2.r,
                    ),
                  ],
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.close,
                    size: 32.r,
                    color: AppTheme.accentBlue,
                  ),
                  onPressed: () =>
                      homeController.setGratitudeFormForFriendsGarden(false),
                  padding: EdgeInsets.all(12.r),
                  constraints: BoxConstraints(minWidth: 56.w, minHeight: 56.h),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  // Widget _buildGratitudeForm() {
  //   return SafeArea(
  //     child: SingleChildScrollView(
  //       padding: EdgeInsets.all(20.w),
  //       child: Form(
  //         key: _formKey,
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             // Back button
  //             IconButton(
  //               icon: Icon(Icons.arrow_back, size: 32.r),
  //               color: AppTheme.textDark,
  //               onPressed: () => homeController.setGratitudeForm(false),
  //             ),
  //             SizedBox(height: 16.h),
  //             // Single vibrant card with question and text field
  //             Container(
  //               decoration: BoxDecoration(
  //                 // gradient: LinearGradient(
  //                 //   colors: [
  //                 //     AppTheme.primaryGreen,
  //                 //     AppTheme.accentBlue,
  //                 //     AppTheme.accentPink,
  //                 //     AppTheme.accentPurple,
  //                 //   ],
  //                 //   begin: Alignment.topLeft,
  //                 //   end: Alignment.bottomRight,
  //                 // ),
  //                 color: AppTheme.accentBlueLight,
  //                 borderRadius: BorderRadius.circular(28.r),
  //                 boxShadow: [
  //                   BoxShadow(
  //                     color: AppTheme.accentBlue.withOpacity(0.4),
  //                     blurRadius: 20.r,
  //                     spreadRadius: 4.r,
  //                   ),
  //                 ],
  //               ),
  //               padding: EdgeInsets.all(28.r),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   // Question section
  //                   Row(
  //                     children: [
  //                       Container(
  //                         padding: EdgeInsets.all(12.r),
  //                         decoration: BoxDecoration(
  //                           color: AppTheme.surfaceWhite.withOpacity(0.3),
  //                           shape: BoxShape.circle,
  //                         ),
  //                         child: Text('💭', style: TextStyle(fontSize: 32.sp)),
  //                       ),
  //                       SizedBox(width: 16.w),
  //                       Expanded(
  //                         child: Text(
  //                           'Today\'s Question',
  //                           style: Theme.of(context).textTheme.headlineSmall
  //                               ?.copyWith(
  //                                 color: Colors.white,
  //                                 fontWeight: FontWeight.w700,
  //                               ),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                   SizedBox(height: 20.h),
  //                   GetBuilder<GratitudeController>(
  //                     builder: (controller) {
  //                       return Text(
  //                         controller.todayQuestion,
  //                         style: Theme.of(context).textTheme.bodyLarge
  //                             ?.copyWith(
  //                               color: Colors.white,
  //                               fontSize: 20.sp,
  //                               height: 1.5,
  //                               fontWeight: FontWeight.w600,
  //                             ),
  //                       );
  //                     },
  //                   ),
  //                   SizedBox(height: 24.h),
  //                   CustomTextFormField(
  //                     controller:
  //                         gratitudeController.gratitudeEntryTextController,
  //                     validator: (value) =>
  //                         AppValidators.validateNotEmpty(value, 'Entry'),
  //                     hintText: 'Type your answer here... 🌟',
  //                     minLines: 4,
  //                     fillColor: AppTheme.surfaceWhite,
  //                     borderColor: AppTheme.surfaceWhite,
  //                   ),
  //                   SizedBox(height: 24.h),
  //                   // Flower selector
  //                   GetBuilder<FlowerController>(
  //                     builder: (flowerController) {
  //                       return FlowerSelector(
  //                         onFlowerSelected: (flower) {
  //                           flowerController.selectFlower(flower);
  //                         },
  //                         selectedFlower: flowerController.selectedFlower,
  //                       );
  //                     },
  //                   ),
  //                   SizedBox(height: 24.h),
  //                   // Submit button
  //                   GetBuilder<GratitudeController>(
  //                     builder: (controller) {
  //                       return CustomButton(
  //                         buttonText: 'Plant My Flower',
  //                         isLoading: controller.isLoading,
  //                         onTap: _submitGratitude,
  //                         buttonColor: AppTheme.accentPurple,
  //                       );
  //                     },
  //                   ),
  //                   SizedBox(height: 20.h),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildGardenViewMode() {
    return SafeArea(
      child: Stack(
        children: [
          // Cross button
          Positioned(
            top: 16.h,
            right: 20.w,
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.surfaceWhite,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 12.r,
                    spreadRadius: 2.r,
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(
                  Icons.close,
                  size: 32.r,
                  color: AppTheme.primaryGreen,
                ),
                onPressed: () => homeController.toggleGardenViewMode(),
                padding: EdgeInsets.all(12.r),
                constraints: BoxConstraints(minWidth: 56.w, minHeight: 56.h),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyFlowersScreen() {
    return FutureBuilder<(int, List<bool>)>(
      future: getStreakData(authController.userModel?.uid ?? ''),
      builder: (context, snapshot) {
        final streak = snapshot.data?.$1 ?? 0;
        return Container(
          color: AppTheme.textDark.withOpacity(0.6),
          height: double.infinity,
          child: MyFlowersScreen(streak: streak),
        );
      },
    );
  }

  Widget _buildSharedGardenScreen() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
          ),
          child: SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(0, 0.05),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: const Interval(0.0, 1.0, curve: Curves.easeOutCubic),
                  ),
                ),
            child: child,
          ),
        );
      },
      child: Container(
        key: const ValueKey('shared_garden'),
        color: AppTheme.textDark.withOpacity(0.6),
        height: double.infinity,
        child: SharedGardenScreen(),
      ),
    );
  }

  Widget _buildProfileScreen() {
    return Container(
      color: AppTheme.textDark.withOpacity(0.6),
      height: double.infinity,
      child: ProfileScreen(),
    );
  }

  Widget _buildEditAvatar() {
    final user = authController.userModel;
    if (user == null) {
      return Container();
    }

    // Navigate to the new modular avatar builder screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.to(() => AvatarSelectionScreen(user: user));
      homeController.toggleShowEditAvatar(); // Close the overlay
    });

    return Container();
  }

  Widget _buildStreakView() {
    return GetBuilder<HomeController>(
      builder: (controller) {
        final streakCount = controller.newStreakCount ?? 0;
        return Container(
          color: AppTheme.textDark.withOpacity(0.6),
          height: double.infinity,
          child: Container(
            color: AppTheme.secondaryYellow,
            height: double.infinity,
            child: SafeArea(
              child: Stack(
                children: [
                  // Content
                  SingleChildScrollView(
                    padding: EdgeInsets.all(20.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // SizedBox(height: 100.h),
                        // Celebration emoji
                        Text('🎉', style: TextStyle(fontSize: 100.sp)),
                        SizedBox(height: 10.h),
                        // Title
                        Text(
                          'Amazing!',
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 42.sp,
                                letterSpacing: 0.5,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 8.r,
                                    offset: Offset(0, 4.h),
                                  ),
                                ],
                              ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 24.h),
                        // Streak count
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 40.w,
                            vertical: 24.h,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppTheme.secondaryOrange,
                                AppTheme.secondaryYellow,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(32.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 24.r,
                                spreadRadius: 4.r,
                                offset: Offset(0, 8.h),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Text('🔥', style: TextStyle(fontSize: 64.sp)),
                              SizedBox(height: 16.h),
                              Text(
                                '$streakCount',
                                style: Theme.of(context).textTheme.headlineLarge
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 72.sp,
                                      letterSpacing: 0.5,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black.withOpacity(0.3),
                                          blurRadius: 8.r,
                                          offset: Offset(0, 4.h),
                                        ),
                                      ],
                                    ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'Day Streak!',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 32.sp,
                                      letterSpacing: 0.5,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black.withOpacity(0.3),
                                          blurRadius: 6.r,
                                          offset: Offset(0, 3.h),
                                        ),
                                      ],
                                    ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 40.h),
                        // Message
                        Text(
                          'You\'re doing great!\nKeep sharing what makes you happy!',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontSize: 22.sp,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.3,
                                height: 1.5,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 4.r,
                                    offset: Offset(0, 2.h),
                                  ),
                                ],
                              ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 120.h),
                      ],
                    ),
                  ),
                  // Continue button at bottom
                  Positioned(
                    bottom: 40.h,
                    left: 20.w,
                    right: 20.w,
                    child: CustomButton(
                      // continue arrow icon
                      buttonText: 'Continue \u2192',
                      buttonColor: AppTheme.secondaryOrange,
                      onTap: () {
                        // Flower unlock is now checked automatically after gratitude submission
                        // No need to check here - just close the streak view
                        controller.closeStreakView();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGardenJoinedView() {
    return Stack(
      children: [
        // Transparent background overlay
        Positioned.fill(
          child: Container(color: AppTheme.textDark.withOpacity(0.6)),
        ),
        // Content centered
        Center(
          child: Padding(
            padding: EdgeInsets.all(32.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Celebration emoji
                Container(
                  width: 120.w,
                  height: 120.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text('🌿', style: TextStyle(fontSize: 60.sp)),
                  ),
                ),
                SizedBox(height: 24.h),
                // Title
                Text(
                  'Yay! You joined a garden! 🎉',
                  style: GoogleFonts.fredoka(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: 0.5,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4.r,
                        offset: Offset(0, 2.h),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20.h),
                // What happened message
                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'What just happened?',
                        style: GoogleFonts.nunito(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 12.h),
                      // Owner name with avatar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'You joined ',
                            style: GoogleFonts.nunito(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              height: 1.4,
                            ),
                          ),
                          if (homeController.joinedGardenOwner != null)
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6.w),
                              child: UserAvatar(
                                userModel: homeController.joinedGardenOwner,
                                radius: 18.sp,
                              ),
                            ),
                          Text(
                            '${homeController.joinedGardenOwnerName ?? 'your friend'}\'s garden!',
                            style: GoogleFonts.nunito(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Now you can see their flowers and share gratitude together! 🌸',
                        style: GoogleFonts.nunito(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                // What you can do
                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'What can you do?',
                        style: GoogleFonts.nunito(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16.h),
                      _buildActionItem(
                        '👀',
                        'See all the beautiful flowers in the garden',
                      ),
                      SizedBox(height: 12.h),
                      _buildActionItem(
                        '💝',
                        'Add your own gratitude to help flowers grow',
                      ),
                      SizedBox(height: 12.h),
                      _buildActionItem(
                        '🎯',
                        'Take turns sharing what makes you happy',
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 32.h),
                // Continue button
                GestureDetector(
                  onTap: () {
                    homeController.closeGardenJoinedView();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 18.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 12.r,
                          spreadRadius: 2.r,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        'Let\'s Go! 🌱',
                        style: GoogleFonts.fredoka(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.accentBlue,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionItem(String emoji, String text) {
    return Row(
      children: [
        Text(emoji, style: TextStyle(fontSize: 24.sp)),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.nunito(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNewFlowerUnlockedView() {
    return GetBuilder<HomeController>(
      builder: (controller) {
        final flowerIndex = controller.newUnlockedFlowerIndex;
        if (flowerIndex == null) {
          return Container();
        }

        final flower = FlowerController.allFlowers[flowerIndex];
        return _NewFlowerUnlockedAnimation(
          flower: flower,
          flowerIndex: flowerIndex,
          onComplete: () {
            controller.closeNewFlowerUnlockedView();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundGreen,
      body: GetBuilder<HomeController>(
        builder: (homeController) {
          return Stack(
            children: [
              if (homeController.showFriendGarden &&
                  homeController.friendGardenId != null) ...[
                _buildFriendGardenView(),
              ] else ...[
                // Garden background
                _buildGardenBackground(),
                // Foreground UI
                _buildForegroundUI(),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _NewFlowerUnlockedAnimation extends StatefulWidget {
  final FlowerModel flower;
  final int flowerIndex;
  final VoidCallback onComplete;

  const _NewFlowerUnlockedAnimation({
    required this.flower,
    required this.flowerIndex,
    required this.onComplete,
  });

  @override
  State<_NewFlowerUnlockedAnimation> createState() =>
      _NewFlowerUnlockedAnimationState();
}

class _NewFlowerUnlockedAnimationState
    extends State<_NewFlowerUnlockedAnimation>
    with TickerProviderStateMixin {
  late AnimationController _scrapeController;
  late AnimationController _revealController;
  late AnimationController _celebrationController;
  late Animation<double> _scrapeAnimation;
  late Animation<double> _revealAnimation;

  @override
  void initState() {
    super.initState();

    // Scrape animation (locked flower scraping off)
    _scrapeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Reveal animation (unlocked flower appearing)
    _revealController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    // Celebration animation (bouncing/sparkles)
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _scrapeAnimation = Tween<double>(begin: 0.01, end: 1.0).animate(
      CurvedAnimation(parent: _scrapeController, curve: Curves.easeInOut),
    );

    _revealAnimation = Tween<double>(begin: 0.0, end: 0.9).animate(
      CurvedAnimation(parent: _revealController, curve: Curves.easeOutBack),
    );

    // Start animations in sequence
    _scrapeController.forward().then((_) {
      _revealController.forward();
      _celebrationController.repeat();
    });
  }

  @override
  void dispose() {
    _scrapeController.dispose();
    _revealController.dispose();
    _celebrationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.textDark.withOpacity(0.6),
      height: double.infinity,
      child: Container(
        // color: AppTheme.accentPurple,
        height: double.infinity,
        width: double.infinity,
        child: SafeArea(
          child: Stack(
            children: [
              // Content
              SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 80.h),
                    // Celebration emojis
                    // AnimatedBuilder(
                    //   animation: _celebrationAnimation,
                    //   builder: (context, child) {
                    //     return Transform.scale(
                    //       scale: 1.0 + (_celebrationAnimation.value * 0.2),
                    //       child: Text('🎉', style: TextStyle(fontSize: 100.sp)),
                    //     );
                    //   },
                    // ),
                    // SizedBox(height: 32.h),
                    // Title
                    Text(
                      'Wow! New Flower!',
                      style: Theme.of(context).textTheme.headlineLarge
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 40.sp,
                            letterSpacing: 0.5,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 8.r,
                                offset: Offset(0, 4.h),
                              ),
                            ],
                          ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 40.h),
                    // Flower animation container
                    Container(
                      width: 300.w,
                      height: 300.w,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceWhite,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 30.r,
                            spreadRadius: 8.r,
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Unlocked flower (revealed)
                          AnimatedBuilder(
                            animation: _revealAnimation,
                            builder: (context, child) {
                              return Opacity(
                                opacity: _revealAnimation.value,
                                child: Transform.scale(
                                  scale: 0.5 + (_revealAnimation.value * 0.5),
                                  child: widget.flower.imageUrl != null
                                      ? ClipOval(
                                          child: Image.asset(
                                            widget.flower.imageUrl!,
                                            width: 280.w,
                                            height: 280.w,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                                  return Icon(
                                                    Icons.local_florist,
                                                    size: 140.r,
                                                    color:
                                                        AppTheme.primaryGreen,
                                                  );
                                                },
                                          ),
                                        )
                                      : Icon(
                                          Icons.local_florist,
                                          size: 140.r,
                                          color: AppTheme.primaryGreen,
                                        ),
                                ),
                              );
                            },
                          ),
                          // Locked flower (scraping off)
                          AnimatedBuilder(
                            animation: _scrapeAnimation,
                            builder: (context, child) {
                              return ClipPath(
                                clipper: _ScrapeClipper(_scrapeAnimation.value),
                                child: widget.flower.lockedImageUrl != null
                                    ? ClipOval(
                                        child: Image.asset(
                                          widget.flower.lockedImageUrl!,
                                          width: 280.w,
                                          height: 280.w,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : Container(
                                        width: 280.w,
                                        height: 280.w,
                                        color: Colors.grey,
                                        child: Icon(
                                          Icons.lock,
                                          size: 140.r,
                                          color: Colors.white,
                                        ),
                                      ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 32.h),
                    // Flower name
                    AnimatedBuilder(
                      animation: _revealAnimation,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _revealAnimation.value,
                          child: Text(
                            '${widget.flower.name} Flower',
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 32.sp,
                                  letterSpacing: 0.5,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 6.r,
                                      offset: Offset(0, 3.h),
                                    ),
                                  ],
                                ),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 24.h),
                    // Message
                    AnimatedBuilder(
                      animation: _revealAnimation,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _revealAnimation.value,
                          child: Text(
                            'You unlocked a beautiful flower!\nKeep sharing gratitude to get more!',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.3,
                                  height: 1.5,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 4.r,
                                      offset: Offset(0, 2.h),
                                    ),
                                  ],
                                ),
                            textAlign: TextAlign.center,
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 60.h),
                  ],
                ),
              ),
              // Continue button at bottom
              Positioned(
                top: 20.h,
                right: 20.w,
                child: GestureDetector(
                  onTap: widget.onComplete,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceWhite,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 12.r,
                          spreadRadius: 2.r,
                        ),
                      ],
                    ),
                    padding: EdgeInsets.all(12.r),
                    child: Icon(
                      Icons.close,
                      color: AppTheme.accentBlue,
                      size: 28.r,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom clipper for scraping animation
class _ScrapeClipper extends CustomClipper<Path> {
  final double progress;

  _ScrapeClipper(this.progress);

  @override
  Path getClip(Size size) {
    final path = Path();
    if (progress < 1.0) {
      // Create a diagonal scrape effect
      final scrapeHeight = size.height * (1.0 - progress);
      path.moveTo(0, size.height);
      path.lineTo(0, scrapeHeight);
      path.lineTo(size.width, scrapeHeight - size.height * 0.3 * progress);
      path.lineTo(size.width, size.height);
      path.close();
    }
    return path;
  }

  @override
  bool shouldReclip(_ScrapeClipper oldClipper) =>
      oldClipper.progress != progress;
}
