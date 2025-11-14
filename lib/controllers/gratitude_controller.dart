import 'dart:math';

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

  final List<String> questions = [
    '🌸 What made you smile today?',
    '💝 Who are you thankful for today?',
    '⭐ What did you do that made you proud?',
    '🌺 What beautiful thing did you see in nature?',
    '🎨 What special talent are you happy you have?',
    '💪 What challenge did you overcome today?',
    '😊 What happy memory makes you smile?',
    '🎉 What are you excited about?',
    '🤗 Who was kind to you today?',
    '🏠 What makes your home special?',
    '🌞 What made today a good day?',
    '🎁 What gift are you grateful for?',
    '🍎 What yummy food are you thankful for?',
    '👨‍👩‍👧‍👦 What do you love about your family?',
    '🐾 What animal friend are you grateful for?',
    '📚 What did you learn today that was fun?',
    '🎵 What music or sound made you happy?',
    '🌈 What color made you smile today?',
    '🎨 What creative thing did you do today?',
    '💤 What made you feel cozy and safe?',
  ];

  String todayQuestion = '';
  String? _lastDailyQuestion; // Store today's daily question

  @override
  void onInit() {
    super.onInit();
    getTodayQuestion();
  }

  /// Get today's question based on date seed (same question all day)
  void getTodayQuestion() {
    final today = DateTime.now();
    final dateSeed = '${today.year}-${today.month}-${today.day}';

    // Use date as seed for consistent daily question
    final seed = dateSeed.hashCode;
    final random = Random(seed);

    // Shuffle questions based on date seed
    final shuffledQuestions = List<String>.from(questions);
    shuffledQuestions.shuffle(random);

    // Get first question from shuffled list
    todayQuestion = shuffledQuestions.first;
    _lastDailyQuestion = todayQuestion;
    update();
  }

  /// Get a new random question after answering (different from today's daily question)
  void getNewQuestionAfterAnswer() {
    final availableQuestions = questions
        .where((q) => q != _lastDailyQuestion)
        .toList();
    if (availableQuestions.isEmpty) {
      // If only one question, just use it
      todayQuestion = questions[Random().nextInt(questions.length)];
    } else {
      todayQuestion =
          availableQuestions[Random().nextInt(availableQuestions.length)];
    }
    update();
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
      getNewQuestionAfterAnswer(); // Shuffle to new question after answering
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
