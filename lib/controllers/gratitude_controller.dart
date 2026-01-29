import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/flower_controller.dart';
import 'package:gratitude_garden/controllers/nav_controller.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/models/garden_model.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/models/streak_model.dart';
import 'package:gratitude_garden/models/user_model.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:gratitude_garden/views/screens/streak_screen.dart';

class GratitudeController extends GetxController {
  final TextEditingController gratitudeEntryTextController =
      TextEditingController();
  bool isLoading = false;

  // Questions loaded from Firebase
  List<String> questions = [];
  bool _questionsLoaded = false;

  String todayQuestion = '';

  @override
  void onInit() {
    super.onInit();
    _loadQuestions();
  }

  /// Load questions from Firebase
  Future<void> _loadQuestions() async {
    try {
      questions = await DbServices.getGratitudeQuestions();
      _questionsLoaded = true;
      // Get today's question after loading questions
      await getTodayQuestion();
    } catch (e) {
      // If loading fails, use empty list and log error
      questions = [];
      _questionsLoaded = true;
      print('Error loading questions from Firebase: $e');
      // Still try to get question (will show empty if no questions)
      await getTodayQuestion();
    }
  }

  /// Get question based on total gratitude entries (sequential, cycles through questions)
  /// Entry 1 = question 0, Entry 2 = question 1, ..., Entry N = question (N-1), cycles after all questions
  Future<void> getTodayQuestion({int? totalEntries}) async {
    // Ensure questions are loaded before proceeding
    if (!_questionsLoaded) {
      await _loadQuestions();
    }

    // If no questions loaded, set empty question
    if (questions.isEmpty) {
      todayQuestion = '';
      update();
      return;
    }

    int entriesCount = totalEntries ?? 0;

    // If totalEntries not provided, try to get it from garden controller
    if (totalEntries == null) {
      try {
        final authController = Get.find<AuthController>();
        final userGardenId = authController.userModel?.myGardenId;
        if (userGardenId != null) {
          final garden = await DbServices.getGarden(gardenId: userGardenId);
          entriesCount = garden?.totalEntries ?? 0;
        }
      } catch (e) {
        // If error, default to 0
        entriesCount = 0;
      }
    }

    // Get question index based on entry count, cycles after all questions
    final questionIndex = entriesCount % questions.length;
    todayQuestion = questions[questionIndex];
    update();
  }

  /// Get the next question in sequence after answering
  /// This will be called after an entry is submitted, so we use the new total count
  Future<void> getNewQuestionAfterAnswer({int? totalEntries}) async {
    await getTodayQuestion(totalEntries: totalEntries);
  }

  Future<void> submitGratitude({
    required FlowerModel flower,
    required String gardenId,
    double? positionX,
    double? positionY,
  }) async {
    try {
      isLoading = true;
      update();
      final GratitudeEntryModel entry = GratitudeEntryModel(
        question: todayQuestion,
        entry: gratitudeEntryTextController.text.trim(),
        userId: FirebaseAuth.instance.currentUser?.uid,
        attachedFlower: flower.name,
        positionX: positionX,
        positionY: positionY,
      );
      final results = await Future.wait([
        _setLastGratitudeEntry(gardenId),
        DbServices.hasTodayStreak(entry.userId ?? ''),
      ]);

      final GardenModel? gardenModel = results[0] as GardenModel?;
      final bool hasTodayStreak = results[1] as bool;

      await Future.wait([
        DbServices.addGratitudeEntry(gardenId: gardenId, entry: entry),
        DbServices.updateGardenLastEntry(
          gardenId: gardenId,
          garden: gardenModel!,
        ),
        if (!hasTodayStreak)
          DbServices.addStreak(StreakModel(userId: entry.userId)),
      ]);

      // Get user's own garden to check totalEntries for flower unlock
      final authController = Get.find<AuthController>();
      final userGardenId = authController.userModel?.myGardenId;
      if (userGardenId != null) {
        final userGarden = await DbServices.getGarden(gardenId: userGardenId);
        final totalEntries = userGarden?.totalEntries ?? 0;

        // Check for flower unlock based on gratitude count in user's own garden
        if (totalEntries > 0) {
          final flowerController = Get.find<FlowerController>();
          await flowerController.checkAndUnlockFlower(totalEntries);
        }
      }

      gratitudeEntryTextController.clear();
      // Get updated total entries for sequential question
      int totalEntries = 0;
      if (userGardenId != null) {
        final updatedGarden = await DbServices.getGarden(
          gardenId: userGardenId,
        );
        totalEntries = updatedGarden?.totalEntries ?? 0;
      }
      await getNewQuestionAfterAnswer(totalEntries: totalEntries);
      if (!hasTodayStreak) {
        Get.to(StreakPage());
      } else {
        final isFromSharedPage = Get.put(NavController()).tabIndex == 3;
        Get.put(NavController()).changeTabIndex(2);
        if (isFromSharedPage) {
          Get.put(NavController()).changeTabIndex(3);
          Get.back();
        }
      }
      // Get.put( NavController()).changeTabIndex(2);
      // Get.snackbar(
      //   'Success',
      //   'Gratitude entry submitted successfully!',
      //   snackPosition: SnackPosition.BOTTOM,
      // );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to submit gratitude entry: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<GardenModel?> _setLastGratitudeEntry(String gardenId) async {
    GardenModel? gardenModel = await DbServices.getGarden(gardenId: gardenId);
    if (gardenModel != null) {
      String myUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
      int indexInParticipantsList =
          gardenModel.participantsList?.indexOf(myUserId) ?? 0;
      String? nextTurnUserId = gardenModel.participantsList?.last == myUserId
          ? gardenModel.participantsList?.first
          : gardenModel.participantsList?[indexInParticipantsList + 1];
      UserModel? user = await DbServices.getUserData(nextTurnUserId ?? '');
      gardenModel.gratitudeTurn = nextTurnUserId;
      gardenModel.gratitudeTurnName = user?.displayName;
      gardenModel.lastEntryBy = myUserId;
      gardenModel.lastEntryAt = Timestamp.now();
    }
    return gardenModel;
  }
}
