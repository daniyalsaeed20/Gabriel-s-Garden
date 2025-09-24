import 'package:cloud_firestore/cloud_firestore.dart';

class Flower {
  String? id;
  String? name;
  String? description;
  String? imageUrl;

  Flower({this.id, this.name, this.description, this.imageUrl});

  factory Flower.fromDocumentSnapshot(DocumentSnapshot doc) {
    final docData = doc.data() as Map<String, dynamic>;
    return Flower(
      id: doc.id,
      name: docData['name'] ?? '',
      description: docData['description'] ?? '',
      imageUrl: docData['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
    };
  }
}
