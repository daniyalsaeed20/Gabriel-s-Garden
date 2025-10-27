import 'package:cloud_firestore/cloud_firestore.dart';

class GardenInviteModel {
  String? id;
  String? gardenId;
  String? ownerId;
  Timestamp? createdAt;
  bool? used;

  GardenInviteModel({
    this.id,
    this.gardenId,
    this.ownerId,
    this.createdAt,
    this.used = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'gardenId': gardenId,
      'ownerId': ownerId,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'used': used ?? false,
    };
  }

  factory GardenInviteModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GardenInviteModel(
      id: doc.id,
      gardenId: data['gardenId'],
      ownerId: data['ownerId'],
      createdAt: data['createdAt'] as Timestamp?,
      used: data['used'] ?? false,
    );
  }
}
