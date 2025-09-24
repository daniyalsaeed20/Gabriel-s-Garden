import 'package:cloud_firestore/cloud_firestore.dart';

class GratitudeEntryModel {
  String? id;
  String? question;
  String? entry;
  String? userId;
  Timestamp? createdAt;
  String? attachedFlowerId;

  

  GratitudeEntryModel({
    this.id,
    this.question,
    this.entry,
    this.userId,
    this.createdAt,
    this.attachedFlowerId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'entry': entry,
      'userId': userId,
      'createdAt': createdAt ?? Timestamp.now(),
      'attachedFlowerId': attachedFlowerId,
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
      attachedFlowerId: docData['attachedFlowerId'],
    );
  }
}
