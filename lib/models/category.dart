class Category {
  final String id;
  final String name;
  final String image;
  final String createdAt;

  const Category({
    required this.id,
    required this.name,
    required this.image,
    required this.createdAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      image: json['image'] as String,
      createdAt: json['createdAt'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'image': image,
        'createdAt': createdAt,
      };

  Category copyWith({String? name, String? image}) {
    return Category(
      id: id,
      name: name ?? this.name,
      image: image ?? this.image,
      createdAt: createdAt,
    );
  }
}
