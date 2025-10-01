import 'package:cloud_firestore/cloud_firestore.dart';

class GratitudeEntryModel {
  String? id;
  String? question;
  String? entry;
  String? userId;
  Timestamp? createdAt;
  String? attachedFlower;

  

  GratitudeEntryModel({
    this.id,
    this.question,
    this.entry,
    this.userId,
    this.createdAt,
    this.attachedFlower,
  });

  Map<String, dynamic> toMap() {
    return {
      'question': question,
      'entry': entry,
      'userId': userId,
      'createdAt': createdAt ?? Timestamp.now(),
      'attachedFlower': attachedFlower,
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
    );
  }
}
