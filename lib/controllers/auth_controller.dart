import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/shared_garden_controller.dart';
import 'package:gratitude_garden/models/garden_model.dart';
import 'package:gratitude_garden/models/user_model.dart';
import 'package:gratitude_garden/services/auth_services.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:gratitude_garden/views/screens/auth_screens/login_screen.dart';
import 'package:gratitude_garden/views/screens/nav_screens/nav_page.dart';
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
    final hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;

    // 🌀 Show onboarding first if user hasn’t seen it
    if (!hasSeenOnboarding) {
      Get.offAll(() => const OnboardingPage());
      return;
    }

    // 🔥 Listen to Firebase Auth changes
    FirebaseAuth.instance.authStateChanges().listen((User? user) async {
      if (user == null) {
        Get.offAll(() => LoginScreen());
      } else {
        await _getUserData();
        if (userModel == null) {
          await _addUserData();
        }
        if (userModel != null) {
          Get.offAll(() => const NavPage());
        } else {
          signOut();
        }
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
      _handleAuthFlow();
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      isLoading = true;
      update();
      // Simulate a network request
      await AuthServices.signIn(email: email, password: password);
      _handleAuthFlow();
    } catch (e) {
      Get.snackbar('Error', e.toString());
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
}
