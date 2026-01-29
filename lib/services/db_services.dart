import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gratitude_garden/models/garden_invite_model.dart';
import 'package:gratitude_garden/models/garden_model.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/models/streak_model.dart';
import 'package:gratitude_garden/models/user_model.dart';
import 'package:gratitude_garden/utils/app_extentions.dart';

class DbServices {
  static CollectionReference usersRef = FirebaseFirestore.instance.collection(
    'users',
  );
  static CollectionReference gardenRef = FirebaseFirestore.instance.collection(
    'garden',
  );
  static CollectionReference gardenInviteRef = FirebaseFirestore.instance
      .collection('gardenInvites');

  static CollectionReference gratitudeEntriesRef(String gardenId) {
    return gardenRef.doc(gardenId).collection('gratitude_entries');
  }

  static CollectionReference streakRef(String userId) {
    return usersRef.doc(userId).collection('streak');
  }

  static CollectionReference gratitudeQuestionsRef =
      FirebaseFirestore.instance.collection('gratitude_questions');

  // -------------------- Gratitude Questions Management -------------------

  /// Fetch all gratitude questions from Firebase, ordered by index
  static Future<List<String>> getGratitudeQuestions() async {
    try {
      QuerySnapshot snapshot = await gratitudeQuestionsRef
          .orderBy('order', descending: false)
          .get();
      
      if (snapshot.docs.isEmpty) {
        // Return empty list if no questions found
        return [];
      }
      
      return snapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .map((data) => data['text'] as String)
          .toList();
    } catch (e) {
      throw Exception('Failed to get gratitude questions: $e');
    }
  }

  /// ONE-TIME FUNCTION: Populate gratitude questions in Firebase
  /// This function should be called once to add all questions to Firebase
  /// Delete this function after use
  static Future<void> populateGratitudeQuestions() async {
    try {
      final questions = [
        'What is your name?',
        'What is your favorite color?',
        'What is your favorite game to play?',
        'What is your favorite subject in school?',
        'What is your favorite toy?',
        'Who is your favorite teacher?',
        'What is your favorite thing to eat?',
        'What is your favorite movie?',
        'Who do you live with?',
        'Where do you go to school?',
        'What is your favorite animal?',
        'What is your favorite song?',
        'What made you happy today?',
        'What is your favorite time of the year?',
        'What do you want to be when you grow up?',
        'Who was nice to you today?',
        'What is your favorite flower?',
        'What helps you feel better when you are sad?',
        'What was the best birthday present you\'ve ever received?',
        'Who is your favorite superhero?',
        'What is your favorite kind of ice cream?',
        'Who is your favorite grown-up?',
        'What do you like the most about yourself?',
        'What made you laugh today?',
        'What\'s the bravest thing you\'ve ever done?',
        'What made you smile today?',
        'What was the best part of your day today?',
        'Who did you make smile today?',
        'What is your happiest memory?',
        'How can you make the world a better place tomorrow?',
      ];

      // Delete all existing questions first (optional - comment out if you want to keep existing)
      // final existingQuestions = await gratitudeQuestionsRef.get();
      // for (var doc in existingQuestions.docs) {
      //   await doc.reference.delete();
      // }

      // Add all questions with order index
      for (int i = 0; i < questions.length; i++) {
        await gratitudeQuestionsRef.add({
          'text': questions[i],
          'order': i,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      print('Successfully populated ${questions.length} gratitude questions to Firebase');
    } catch (e) {
      throw Exception('Failed to populate gratitude questions: $e');
    }
  }

  // -------------------- User Data Management -------------------

  static Future<void> addUserData(UserModel user) async {
    try {
      await usersRef.doc(user.uid).set(user.toMap());
    } catch (e) {
      throw Exception('Failed to add user data: $e');
    }
  }

  static Future<void> updateUserGardenId({
    required String userId,
    required String gardenId,
  }) async {
    try {
      await usersRef.doc(userId).update({myGardenIdKey: gardenId});
    } catch (e) {
      throw Exception('Failed to update user data: $e');
    }
  }

  static Future<void> updateUserUnlockedFlowers({
    required String userId,
    required String newFlowerId,
  }) async {
    try {
      await usersRef.doc(userId).update({
        unlockedFlowersKey: FieldValue.arrayUnion([newFlowerId]),
      });
    } catch (e) {
      throw Exception('Failed to update user data: $e');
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

  // -------------------- Garden Management -------------------

  static Future<DocumentReference> addGarden(GardenModel garden) async {
    try {
      DocumentReference result = await gardenRef.add(garden.toMap());
      return result;
    } catch (e) {
      throw Exception('Failed to add garden data: $e');
    }
  }

  static Future<void> updateGardenLastEntry({
    required String gardenId,
    required GardenModel garden,
  }) async {
    try {
      await gardenRef.doc(gardenId).update({
        ...garden.toMapForLastEntry(),
        'totalEntries': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to add garden data: $e');
    }
  }

  static Future<void> updateGardenInviteCode({
    required String gardenId,
    required String inviteCode,
  }) async {
    try {
      await gardenRef.doc(gardenId).update({'inviteCode': inviteCode});
    } catch (e) {
      throw Exception('Failed to add garden data: $e');
    }
  }

  static Future<List<GardenModel>?> getMySharedGardens({
    required String userId,
  }) async {
    try {
      QuerySnapshot snap = await gardenRef
          .where('participantsList', arrayContains: userId)
          .get();
      if (snap.docs.isNotEmpty) {
        return snap.docs
            .map((e) => GardenModel.fromDocumentSnapshot(e))
            .toList();
      } else {
        return null;
      }
    } catch (e) {
      throw Exception('Failed to get shared gardens: $e');
    }
  }

  static Future<GardenModel?> getGardenByInviteCode({
    required String inviteCode,
  }) async {
    try {
      QuerySnapshot snap = await gardenRef
          .where('inviteCode', isEqualTo: inviteCode)
          .limit(1)
          .get();
      if (snap.docs.isNotEmpty) {
        return GardenModel.fromDocumentSnapshot(snap.docs.first);
      } else {
        return null;
      }
    } catch (e) {
      throw Exception('Failed to get garden data: $e');
    }
  }

  static Future<GardenModel?> getGarden({required String gardenId}) async {
    try {
      DocumentSnapshot doc = await gardenRef.doc(gardenId).get();
      if (doc.exists) {
        return GardenModel.fromDocumentSnapshot(doc);
      } else {
        return null;
      }
    } catch (e) {
      throw Exception('Failed to get garden data: $e');
    }
  }

  // -------------------- Daily Gratitude Entries -------------------
  static Future<void> addGratitudeEntry({
    required String gardenId,
    required GratitudeEntryModel entry,
  }) async {
    try {
      await gratitudeEntriesRef(gardenId).add(entry.toMap());
    } catch (e) {
      throw Exception('Failed to add gratitude entry: $e');
    }
  }

  static Query gratitudeEntriesQuery({required String gardenId}) {
    return gratitudeEntriesRef(gardenId).orderBy('createdAt', descending: true);
  }

  /// Update position index for a gratitude entry (for migration)
  static Future<void> updateGratitudeEntryPosition({
    required String gardenId,
    required String entryId,
    required int positionIndex,
  }) async {
    try {
      await gratitudeEntriesRef(gardenId).doc(entryId).update({
        'positionIndex': positionIndex,
      });
    } catch (e) {
      throw Exception('Failed to update gratitude entry position: $e');
    }
  }

  // -------------------- Daily Streak -------------------
  static Future<void> addStreak(StreakModel streakModel) async {
    try {
      await streakRef(
        streakModel.userId ?? '',
      ).doc(Timestamp.now().toStringDateOnly).set(streakModel.toMap());
    } catch (e) {
      throw Exception('Failed to add streak: $e');
    }
  }

  static Future<bool> hasTodayStreak(String userId) async {
    try {
      final result = await streakRef(userId)
          .where('stringDate', isEqualTo: Timestamp.now().toStringDateOnly)
          .count()
          .get();
      return (result.count ?? 0) > 0;
    } catch (e) {
      throw Exception('Failed to add streak: $e');
    }
  }

  // -------------------- Garden Invites -------------------

  static Future<void> addGardenInvite({
    required String code,
    required GardenInviteModel invite,
  }) async {
    try {
      await gardenInviteRef.doc(code).set(invite.toMap());
    } catch (e) {
      throw Exception('Failed to add garden invite: $e');
    }
  }

  static Future<void> joinGarden({
    required String gardenId,
    required String userId,
  }) async {
    try {
      // Check if garden is full (max 10 people)
      final garden = await getGarden(gardenId: gardenId);
      if (garden == null) {
        throw Exception('Garden not found');
      }
      
      final currentParticipants = garden.participantsList?.length ?? 0;
      if (currentParticipants >= 10) {
        throw Exception('This garden is full! Only 10 people can join a garden. 🌸');
      }
      
      await gardenRef.doc(gardenId).update({
        'participantsList': FieldValue.arrayUnion([userId]),
      });
    } catch (e) {
      throw Exception('Failed to update garden data: $e');
    }
  }
}
