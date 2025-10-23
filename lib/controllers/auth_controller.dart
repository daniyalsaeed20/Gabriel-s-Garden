import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/models/garden_model.dart';
import 'package:gratitude_garden/models/user_model.dart';
import 'package:gratitude_garden/services/auth_services.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:gratitude_garden/views/screens/auth_screens/login_screen.dart';
import 'package:gratitude_garden/views/screens/nav_screens/nav_page.dart';

class AuthController extends GetxController {
  UserModel? userModel;

  // listen to auth state changes in initialization
  @override
  void onInit() {
    super.onInit();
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

  bool isLoading = false;

  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      isLoading = true;
      update();
      await AuthServices.signUp(
        fullName: fullName,
        email: email,
        password: password,
      );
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
          displayName: user.displayName ?? '',
          email: user.email ?? '',
        ),
      );
      DocumentReference gardenRef = await DbServices.addGarden(GardenModel(
          ownerId: user.uid,
          participantsList: [user.uid],
          gratitudeTurn: user.uid,
          gratitudeTurnName: user.displayName ?? ''
        ));
      await DbServices.updateUserGardenId(
        userId: user.uid,
        gardenId: gardenRef.id,
      );

      await _getUserData();
    }
  }
}
