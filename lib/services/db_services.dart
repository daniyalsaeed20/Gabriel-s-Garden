
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gratitude_garden/models/user_model.dart';

class DbServices {
  
  // Add your database service methods here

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
}