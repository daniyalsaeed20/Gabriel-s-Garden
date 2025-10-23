import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
    'What small, everyday joy brought a smile to your face today?',
    'Who is someone you appreciate and why?',
    'What is a recent accomplishment you are proud of?',
    'What is something beautiful you noticed in nature today?',
    'What is a skill or talent you are grateful to have?',
    'What is a challenge you overcame recently and what did you learn from it?',
    'What is a favorite memory that makes you smile?',
    'What is something you are looking forward to and why?',
    'What is a kind gesture someone did for you recently?',
    'What is something about your home that makes you feel safe and comfortable?',
  ];

  String todayQuestion = '';

  @override
  void onInit() {
    super.onInit();
    getTodayQuestion();
  }

  void getTodayQuestion() {
    todayQuestion = questions[Random().nextInt(questions.length)];
    update();
  }

  Future<void> submitGratitude({
    required FlowerModel flower,
    required String gardenId,
  }) async {
    try {
      isLoading = true;
      update();
      final GratitudeEntryModel entry = GratitudeEntryModel(
        question: todayQuestion,
        entry: gratitudeEntryTextController.text.trim(),
        userId: FirebaseAuth.instance.currentUser?.uid,
        attachedFlower: flower.name,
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

      gratitudeEntryTextController.clear();
      getTodayQuestion();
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
