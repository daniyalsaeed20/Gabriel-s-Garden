import 'package:cloud_firestore/cloud_firestore.dart';

class GardenModel {
  String? id;
  String? ownerId;
  Timestamp? createdAt;
  List<String>? participantsList;
  String? gratitudeTurn;
  String? gratitudeTurnName;
  Timestamp? lastGratitudeTurnChangedAt;
  String? lastEntryBy;
  Timestamp? lastEntryAt;
  int? totalEntries;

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
    this.totalEntries,
  });

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'createdAt': createdAt ?? Timestamp.now(),
      'participantsList': participantsList,
      'gratitudeTurn': gratitudeTurn,
      'gratitudeTurnName': gratitudeTurnName,
      'lastGratitudeTurnChangedAt':
          lastGratitudeTurnChangedAt ?? Timestamp.now(),
      'lastEntryBy': lastEntryBy,
      'lastEntryAt': lastEntryAt,
      'totalEntries': totalEntries,
    };
  }

  Map<String, dynamic> toMapForLastEntry() {
    return {
      'gratitudeTurn': gratitudeTurn,
      'gratitudeTurnName': gratitudeTurnName,
      'lastGratitudeTurnChangedAt':
          lastGratitudeTurnChangedAt ?? Timestamp.now(),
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
      participantsList: List<String>.from(docData['participantsList'] ?? []),
      gratitudeTurn: docData['gratitudeTurn'],
      gratitudeTurnName: docData['gratitudeTurnName'],
      lastGratitudeTurnChangedAt:
          docData['lastGratitudeTurnChangedAt'] as Timestamp?,
      lastEntryBy: docData['lastEntryBy'],
      lastEntryAt: docData['lastEntryAt'] as Timestamp?,
      totalEntries: docData['totalEntries'] ?? 0,
    );
  }
}
