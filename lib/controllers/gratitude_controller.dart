import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/models/streak_model.dart';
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

  Future<void> submitGratitude(FlowerModel flower) async {
    try {
      isLoading = true;
      update();
      final GratitudeEntryModel entry = GratitudeEntryModel(
        question: todayQuestion,
        entry: gratitudeEntryTextController.text.trim(),
        userId: FirebaseAuth.instance.currentUser?.uid,
        attachedFlower: flower.name,
      );
      await DbServices.addGratitudeEntry(
        gardenId: Get.find<AuthController>().userModel?.myGardenId ?? '',
        entry: entry,
      );
      await DbServices.addStreak(StreakModel(userId: entry.userId));
      gratitudeEntryTextController.clear();
      getTodayQuestion();
      Get.to(StreakPage());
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
}
