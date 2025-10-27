import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  String? uid;
  String? email;
  String? displayName;
  String? profilePic;
  int? avatarIndex;
  String? phoneNumber;
  String? myGardenId;
  List<String>? unlockedFlowers;

  UserModel({
    this.uid,
    this.email,
    this.displayName,
    this.profilePic,
    this.avatarIndex,
    this.phoneNumber,
    this.myGardenId,
    this.unlockedFlowers,
  });

  // receiving data from server
  factory UserModel.fromDocument(DocumentSnapshot doc) {
    Map<String, dynamic> docData = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: docData['email'],
      displayName: docData['displayName'],
      profilePic: docData['profilePic'],
      avatarIndex: docData['avatarIndex']??0,
      phoneNumber: docData['phoneNumber'],
      myGardenId: docData[myGardenIdKey],
      unlockedFlowers: List<String>.from(docData[unlockedFlowersKey] ?? ['0']),
    );
  }

  // sending data to server
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'profilePic': profilePic,
      'avatarIndex': avatarIndex??0,
      'phoneNumber': phoneNumber,
      myGardenIdKey : myGardenId,
      unlockedFlowersKey: unlockedFlowers??['0'],
    };
  }

}
  final myGardenIdKey = 'myGardenId';
  final unlockedFlowersKey = 'unlockedFlowers';
