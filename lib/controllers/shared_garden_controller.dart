import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedGardenController extends GetxController {
  static const String _processedInitialLinkKey = 'processedInitialLinkCode';

  static String generateInviteCode(String gardenId) {
    // Create a secure hash of the gardenId
    final bytes = utf8.encode(gardenId);
    final digest = sha256.convert(bytes);
    return digest.toString().substring(0, 12); // Shorten for readability
  }

  static void shareGarden(String gardenId) {
    String inviteCode = generateInviteCode(gardenId);
    final link =
        // "gratitudegarden://invite?code=$inviteCode";
        "https://gratitude-garden-cc6ef.web.app/invite?code=$inviteCode";
    Share.share("Join my gratitude garden 🌿\n$link");
  }

  /// Check if an initial link code has already been processed
  static Future<bool> hasProcessedInitialLink(String inviteCode) async {
    final prefs = await SharedPreferences.getInstance();
    final processedCode = prefs.getString(_processedInitialLinkKey);
    return processedCode == inviteCode;
  }

  /// Mark an initial link code as processed
  static Future<void> markInitialLinkAsProcessed(String inviteCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_processedInitialLinkKey, inviteCode);
  }

  /// Clear the processed initial link (call on logout)
  static Future<void> clearProcessedInitialLink() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_processedInitialLinkKey);
  }

  static Future<void> joinGarden(String inviteCode) async {
    final garden = await DbServices.getGardenByInviteCode(
      inviteCode: inviteCode,
    );
    if (garden == null) return;

    final userId = FirebaseAuth.instance.currentUser!.uid;
    final bool alreadyJoined =
        garden.participantsList?.contains(userId) ?? false;

    if (!alreadyJoined) {
      // Check if garden is full before attempting to join
      final currentParticipants = garden.participantsList?.length ?? 0;
      if (currentParticipants >= 10) {
        throw Exception('This garden is full! Only 10 people can join a garden. 🌸');
      }
      
      await DbServices.joinGarden(gardenId: garden.id ?? '', userId: userId);
    } else {
      if (kDebugMode) {
        print('User already in garden');
      }
    }
  }
}
