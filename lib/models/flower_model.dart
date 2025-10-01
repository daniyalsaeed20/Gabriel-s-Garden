class FlowerModel {
  String? name;
  String? description;
  String? imageUrl;
  String? fact;

  FlowerModel({ required this.name, required this.description, required this.imageUrl});

  factory FlowerModel.fromDocumentSnapshot(Map<String,dynamic> map) {
    return FlowerModel(
    
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {

      'name': name,
      'description': description,
      'imageUrl': imageUrl,
    };
  }
}
