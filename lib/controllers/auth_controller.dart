import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/shared_garden_controller.dart';
import 'package:gratitude_garden/models/garden_model.dart';
import 'package:gratitude_garden/models/user_model.dart';
import 'package:gratitude_garden/services/auth_services.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:gratitude_garden/views/screens/auth_screens/email_verification_screen.dart';
import 'package:gratitude_garden/views/screens/auth_screens/login_screen.dart';
import 'package:gratitude_garden/views/screens/home_screen.dart';
import 'package:gratitude_garden/views/screens/onboarding_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  UserModel? userModel;
  String? fullName;

  // listen to auth state changes in initialization
  @override
  void onInit() {
    super.onInit();
    _handleAuthFlow();
  }

  Future<void> _handleAuthFlow() async {
    final prefs = await SharedPreferences.getInstance();

    // 🔥 Listen to Firebase Auth changes
    FirebaseAuth.instance.authStateChanges().listen((User? user) async {
      final hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
      // 🌀 Show onboarding first if user hasn’t seen it
      if (!hasSeenOnboarding) {
        Get.offAll(() => const OnboardingPage());
        return;
      }
      if (user == null) {
        Get.offAll(() => LoginScreen());
        return;
      }
      await _getUserData();
      if (userModel == null) {
        await _addUserData();
      }
      isLoading = false;
      update();
      // Check email verification
      await AuthServices.reloadUser();
      if (!AuthServices.isEmailVerified()) {
        Get.offAll(() => EmailVerificationScreen());
        return;
      }
      if (userModel != null) {
        Get.offAll(() => const HomeScreen());
      } else {
        signOut();
      }
    });
  }

  Future<void> markOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);
  }

  bool isLoading = false;

  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      isLoading = true;
      update();
      this.fullName = fullName;
      await AuthServices.signUp(
        fullName: fullName,
        email: email,
        password: password,
      );
      // // Show email verification popup instead of navigating
      // Get.dialog(const EmailVerificationPopup(), barrierDismissible: false);
    } catch (e) {
      Get.snackbar(
        'Oops! 😔',
        _getChildFriendlyErrorMessage(e.toString()),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53935),
        colorText: Colors.white,
        borderRadius: 20.r,
      );
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      isLoading = true;
      update();
      await AuthServices.signIn(email: email, password: password);
    } catch (e) {
      Get.snackbar(
        'Oops! 😔',
        _getChildFriendlyErrorMessage(e.toString()),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53935),
        colorText: Colors.white,
        borderRadius: 20.r,
      );
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> signOut() async {
    try {
      await AuthServices.signOut();
      userModel = null;
      update();
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> _getUserData() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        userModel = await DbServices.getUserData(user.uid);
        update();
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  Future<void> _addUserData() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await DbServices.addUserData(
        UserModel(
          uid: user.uid,
          displayName: user.displayName ?? fullName ?? '',
          email: user.email ?? '',
        ),
      );
      DocumentReference gardenRef = await DbServices.addGarden(
        GardenModel(
          ownerId: user.uid,
          participantsList: [user.uid],
          gratitudeTurn: user.uid,
          gratitudeTurnName: user.displayName ?? fullName ?? '',
        ),
      );
      await Future.wait([
        DbServices.updateUserGardenId(userId: user.uid, gardenId: gardenRef.id),
        DbServices.updateGardenInviteCode(
          gardenId: gardenRef.id,
          inviteCode: SharedGardenController.generateInviteCode(gardenRef.id),
        ),
      ]);

      await _getUserData();
    }
  }

  /// Resend email verification
  Future<void> resendVerificationEmail() async {
    try {
      // isLoading = true;
      // update();
      await AuthServices.sendEmailVerification();
      Get.snackbar(
        'Great! ✨',
        'Verification email sent! Ask your parent to check the inbox. 📧',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF4CAF50),
        colorText: Colors.white,
        borderRadius: 20.r,
      );
    } catch (e) {
      Get.snackbar(
        'Oops! 😔',
        _getChildFriendlyErrorMessage(e.toString()),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53935),
        colorText: Colors.white,
        borderRadius: 20.r,
      );
    } finally {
      isLoading = false;
      update();
    }
  }

  /// Check if email is verified and navigate accordingly
  Future<void> checkEmailVerification() async {
    try {
      isLoading = true;
      update();
      await AuthServices.reloadUser();

      if (AuthServices.isEmailVerified()) {
        Get.snackbar(
          'Awesome! 🎉',
          'Email verified! Welcome to your garden! 🌸',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF4CAF50),
          colorText: Colors.white,
          borderRadius: 20.r,
        );
        Get.back(); // Close popup
        _handleAuthFlow();
      } else {
        Get.snackbar(
          'Not Yet! ⏳',
          'Please ask your parent to check the email and click the link.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFFF9800),
          colorText: Colors.white,
          borderRadius: 20.r,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Oops! 😔',
        _getChildFriendlyErrorMessage(e.toString()),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53935),
        colorText: Colors.white,
        borderRadius: 20.r,
      );
    } finally {
      isLoading = false;
      update();
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      isLoading = true;
      update();
      await AuthServices.sendPasswordResetEmail(email: email);
      Get.snackbar(
        'Great! ✨',
        'Password reset email sent! Ask your parent to check the inbox. 📧',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF4CAF50),
        colorText: Colors.white,
        borderRadius: 20.r,
      );
    } catch (e) {
      Get.snackbar(
        'Oops! 😔',
        _getChildFriendlyErrorMessage(e.toString()),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53935),
        colorText: Colors.white,
        borderRadius: 20.r,
      );
    } finally {
      isLoading = false;
      update();
    }
  }

  /// Convert error messages to child-friendly language
  String _getChildFriendlyErrorMessage(String error) {
    if (error.toLowerCase().contains('user-not-found') ||
        error.toLowerCase().contains('wrong-password')) {
      return 'Hmm, that email or password doesn\'t look right. Ask your parent to help! 🤔';
    } else if (error.toLowerCase().contains('email-already-in-use')) {
      return 'This email is already used! Try logging in instead. 😊';
    } else if (error.toLowerCase().contains('weak-password')) {
      return 'Your password needs to be stronger! Ask your parent to help make it better. 🔒';
    } else if (error.toLowerCase().contains('invalid-email')) {
      return 'That email doesn\'t look right. Ask your parent to check it! 📧';
    } else if (error.toLowerCase().contains('network')) {
      return 'Oops! No internet connection. Check with your parent! 📡';
    } else if (error.toLowerCase().contains('too-many-requests')) {
      return 'Too many tries! Wait a bit and ask your parent to help. ⏰';
    }
    return 'Something went wrong. Ask your parent to help! 😊';
  }
}
