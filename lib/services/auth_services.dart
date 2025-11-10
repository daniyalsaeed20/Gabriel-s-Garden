import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthServices {

  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;


  static Future<User?> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update the display name
      await userCredential.user?.updateDisplayName(fullName);

      // Send verification email
      await userCredential.user?.sendEmailVerification();

      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      if (e is Exception) {
        throw e;
      }
      throw Exception('An unknown error occurred');
    }
  }

  static Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      if (e is Exception) {
        throw e;
      }
      throw Exception('An unknown error occurred');
    }
  }

  static Future<void> signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      await _googleSignIn.signOut();
    } catch (e) {
      throw Exception('Failed to sign out: $e');
    }
  }

  /// Check if the current user's email is verified
  static bool isEmailVerified() {
    final user = FirebaseAuth.instance.currentUser;
    return user?.emailVerified ?? false;
  }

  /// Send email verification to the current user
  static Future<void> sendEmailVerification() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      } else if (user == null) {
        throw Exception('No user is currently signed in');
      } else {
        throw Exception('Email is already verified');
      }
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      if (e is Exception) {
        throw e;
      }
      throw Exception('Failed to send verification email');
    }
  }

  /// Reload the current user to check for updated verification status
  static Future<void> reloadUser() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      await user?.reload();
    } catch (e) {
      throw Exception('Failed to reload user: $e');
    }
  }

  /// Send password reset email
  static Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Failed to send password reset email');
    } catch (e) {
      if (e is Exception) {
        throw e;
      }
      throw Exception('Failed to send password reset email');
    }
  }
}