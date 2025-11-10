import 'package:cloud_firestore/cloud_firestore.dart';

class GratitudeEntryModel {
  String? id;
  String? question;
  String? entry;
  String? userId;
  Timestamp? createdAt;
  String? attachedFlower;
  double? positionX; // X coordinate for flower position in garden
  double? positionY; // Y coordinate for flower position in garden

  GratitudeEntryModel({
    this.id,
    this.question,
    this.entry,
    this.userId,
    this.createdAt,
    this.attachedFlower,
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
      'positionX': positionX,
      'positionY': positionY,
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
      positionX: docData['positionX']?.toDouble(),
      positionY: docData['positionY']?.toDouble(),
    );
  }
}
