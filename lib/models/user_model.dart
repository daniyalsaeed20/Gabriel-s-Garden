import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  String? uid;
  String? email;
  String? displayName;
  String? profilePic;
  int? avatarIndex; // Deprecated - kept for backward compatibility
  Map<String, int>? avatarConfig; // New modular avatar config: {"skin": 1, "eyes": 1, "hair": 1, "mouth": 1, "shirt": 1}
  String? phoneNumber;
  String? myGardenId;
  List<String>? unlockedFlowers;

  UserModel({
    this.uid,
    this.email,
    this.displayName,
    this.profilePic,
    this.avatarIndex,
    this.avatarConfig,
    this.phoneNumber,
    this.myGardenId,
    this.unlockedFlowers,
  });

  // Get avatar config with migration from avatarIndex
  Map<String, int> getAvatarConfig() {
    if (avatarConfig != null) {
      return avatarConfig!;
    }
    // Migration: Convert old avatarIndex to default modular config
    // Default to all parts at index 1
    return {
      'skin': 1,
      'eyes': 1,
      'hair': 1,
      'mouth': 1,
      'shirt': 1,
    };
  }

  // receiving data from server
  factory UserModel.fromDocument(DocumentSnapshot doc) {
    Map<String, dynamic> docData = doc.data() as Map<String, dynamic>;
    
    // Parse avatarConfig from Firestore
    Map<String, int>? config;
    if (docData['avatarConfig'] != null) {
      final configData = docData['avatarConfig'] as Map<dynamic, dynamic>;
      config = {
        'skin': configData['skin'] ?? 1,
        'eyes': configData['eyes'] ?? 1,
        'hair': configData['hair'] ?? 1,
        'mouth': configData['mouth'] ?? 1,
        'shirt': configData['shirt'] ?? 1,
      };
    }
    
    return UserModel(
      uid: doc.id,
      email: docData['email'],
      displayName: docData['displayName'],
      profilePic: docData['profilePic'],
      avatarIndex: docData['avatarIndex'],
      avatarConfig: config,
      phoneNumber: docData['phoneNumber'],
      myGardenId: docData[myGardenIdKey],
      unlockedFlowers: List<String>.from(docData[unlockedFlowersKey] ?? []),
    );
  }

  // sending data to server
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'profilePic': profilePic,
      'avatarIndex': avatarIndex, // Keep for backward compatibility
      'avatarConfig': avatarConfig ?? getAvatarConfig(),
      'phoneNumber': phoneNumber,
      myGardenIdKey: myGardenId,
      unlockedFlowersKey: unlockedFlowers,
    };
  }
}

final myGardenIdKey = 'myGardenId';
final unlockedFlowersKey = 'unlockedFlowers';
