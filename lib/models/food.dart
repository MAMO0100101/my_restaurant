class Food {
  final String id;
  final String name;
  final String description;
  final int price;
  final String image;
  final String categoryId;
  final String createdAt;

  const Food({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.categoryId,
    required this.createdAt,
  });

  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toInt(),
      image: json['image'] as String,
      categoryId: json['categoryId'] as String,
      createdAt: json['createdAt'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'image': image,
        'categoryId': categoryId,
        'createdAt': createdAt,
      };

  Food copyWith({
    String? name,
    String? description,
    int? price,
    String? image,
    String? categoryId,
  }) {
    return Food(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      image: image ?? this.image,
      categoryId: categoryId ?? this.categoryId,
      createdAt: createdAt,
    );
  }
}
