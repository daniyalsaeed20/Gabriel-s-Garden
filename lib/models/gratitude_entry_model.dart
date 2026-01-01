import 'package:cloud_firestore/cloud_firestore.dart';

class GratitudeEntryModel {
  String? id;
  String? question;
  String? entry;
  String? userId;
  Timestamp? createdAt;
  String? attachedFlower;
  int? positionIndex; // Index into flowerPositions array (0-29)
  // Legacy fields for backward compatibility
  @Deprecated('Use positionIndex instead')
  double? positionX;
  @Deprecated('Use positionIndex instead')
  double? positionY;

  GratitudeEntryModel({
    this.id,
    this.question,
    this.entry,
    this.userId,
    this.createdAt,
    this.attachedFlower,
    this.positionIndex,
    this.positionX,
    this.positionY,
  });

  Map<String, dynamic> toMap() {
    return {
      'question': question,
      'entry': entry,
      'userId': userId,
      'createdAt': createdAt ?? Timestamp.now(),
      'attachedFlower': attachedFlower,
      'positionIndex': positionIndex,
      // Keep legacy fields for backward compatibility during migration
      if (positionX != null) 'positionX': positionX,
      if (positionY != null) 'positionY': positionY,
    };
  }

  factory GratitudeEntryModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    final docData = doc.data() as Map<String, dynamic>;
    return GratitudeEntryModel(
      id: doc.id,
      question: docData['question'],
      entry: docData['entry'],
      userId: docData['userId'],
      createdAt: docData['createdAt'] as Timestamp?,
      attachedFlower: docData['attachedFlower'],
      positionIndex: docData['positionIndex'] != null
          ? (docData['positionIndex'] as num).toInt()
          : null,
      // Keep legacy fields for migration
      positionX: docData['positionX']?.toDouble(),
      positionY: docData['positionY']?.toDouble(),
    );
  }
}
