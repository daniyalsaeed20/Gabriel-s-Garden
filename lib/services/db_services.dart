
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/models/user_model.dart';

class DbServices {
  
  // -------------------- User Data Management -------------------

  static Future<void> addUserData( UserModel user) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set(user.toMap());
    } catch (e) {
      throw Exception('Failed to add user data: $e');
    }
  }

  static Future<UserModel?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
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
      CollectionReference entriesRef = FirebaseFirestore.instance
          .collection('users')
          .doc(entry.userId)
          .collection('gratitude_entries');
      await entriesRef.add(entry.toMap());
    } catch (e) {
      throw Exception('Failed to add gratitude entry: $e');
    }
  }
}