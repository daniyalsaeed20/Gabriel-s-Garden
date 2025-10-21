import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/models/streak_model.dart';
import 'package:gratitude_garden/models/user_model.dart';
import 'package:gratitude_garden/utils/app_extentions.dart';

class DbServices {
  static  CollectionReference usersRef = FirebaseFirestore.instance
      .collection('users');
  static CollectionReference gratitudeEntriesRef = FirebaseFirestore.instance
      .collection('gratitude_entries');

  static CollectionReference streakRef(String userId){
    return usersRef.doc(userId)
      .collection('streak');
  }
  // -------------------- User Data Management -------------------

  static Future<void> addUserData(UserModel user) async {
    try {
      await usersRef.doc(user.uid).set(user.toMap());
    } catch (e) {
      throw Exception('Failed to add user data: $e');
    }
  }

  static Future<UserModel?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await usersRef.doc(uid).get();
      if (doc.exists) {
        return UserModel.fromDocument(doc);
      } else {
        return null;
      }
    } catch (e) {
      throw Exception('Failed to get user data: $e');
    }
  }

  // -------------------- Daily Gratitude Entries -------------------
  static Future<void> addGratitudeEntry(GratitudeEntryModel entry) async {
    try {
      await gratitudeEntriesRef.add(entry.toMap());
    } catch (e) {
      throw Exception('Failed to add gratitude entry: $e');
    }
  }


  static Query userGratitudeEntriesQuery(String userId) {
    return gratitudeEntriesRef
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true);
  }

  // -------------------- Daily Streak -------------------
  static Future<void> addStreak(StreakModel streakModel) async {
    try {
      await streakRef(streakModel.userId??'').doc(Timestamp.now().toStringDateOnly).set(streakModel.toMap());
    } catch (e) {
      throw Exception('Failed to add streak: $e');
    }
  }



}
