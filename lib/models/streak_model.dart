import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gratitude_garden/utils/app_extentions.dart';

class StreakModel {
  String? id;
  String? userId;
  Timestamp? createdAt;
  String? stringDate;
  String? weekDay;

  StreakModel({this.id, this.userId, this.createdAt, this.stringDate, this.weekDay});

  Map<String, dynamic> toMap() {
    final timestamp = createdAt ?? Timestamp.now();
    return {'userId': userId, 'createdAt': timestamp, 'stringDate': timestamp.toStringDateOnly,'weekDay': timestamp.toWeekDay };
  }

  factory StreakModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    final docData = doc.data() as Map<String, dynamic>;
    return StreakModel(
      id: doc.id,
      userId: docData['userId'],
      createdAt: docData['createdAt'] as Timestamp?,
      stringDate: docData['stringDate']?? (docData['createdAt'] as Timestamp?)?.toStringDateOnly,
      weekDay: docData['weekDay']?? (docData['createdAt'] as Timestamp?)?.toWeekDay,
    );
  }
}
