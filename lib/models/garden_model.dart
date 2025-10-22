import 'package:cloud_firestore/cloud_firestore.dart';

class GardenModel {
  String? id;
  String? ownerId;
  Timestamp? createdAt;
  List<String>? participantsList;
  String? gratitudeTurn;
  String? gratitudeTurnName;
  DateTime? lastGratitudeTurnChangedAt;
  String? lastEntryBy;
  DateTime? lastEntryAt;


  GardenModel({
    this.id,
    this.ownerId,
    this.createdAt,
    this.participantsList,
    this.gratitudeTurn,
    this.gratitudeTurnName,
    this.lastGratitudeTurnChangedAt,
    this.lastEntryBy,
    this.lastEntryAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'createdAt': createdAt ?? Timestamp.now(),
      'participantsList': participantsList,
      'gratitudeTurn': gratitudeTurn,
      'gratitudeTurnName': gratitudeTurnName,
      'lastGratitudeTurnChangedAt': lastGratitudeTurnChangedAt ?? DateTime.now(),
      'lastEntryBy': lastEntryBy,
      'lastEntryAt': lastEntryAt,
    };
  }

  factory GardenModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    final docData = doc.data() as Map<String, dynamic>;
    return GardenModel(
      id: doc.id,
      ownerId: docData['ownerId'],
      createdAt: docData['createdAt'] as Timestamp?,
      participantsList: docData['participantsList'],
      gratitudeTurn: docData['gratitudeTurn'],
      gratitudeTurnName: docData['gratitudeTurnName'],
      lastGratitudeTurnChangedAt: docData['lastGratitudeTurnChangedAt'],
      lastEntryBy: docData['lastEntryBy'],
      lastEntryAt: docData['lastEntryAt'],
    );
  }
}
