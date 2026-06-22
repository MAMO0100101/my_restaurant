import 'category.dart';
import 'food.dart';

class DataStore {
  final List<Category> categories;
  final List<Food> foods;

  const DataStore({required this.categories, required this.foods});

  factory DataStore.fromJson(Map<String, dynamic> json) {
    return DataStore(
      categories: (json['categories'] as List)
          .map((e) => Category.fromJson(e as Map<String, dynamic>))
          .toList(),
      foods: (json['foods'] as List)
          .map((e) => Food.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'categories': categories.map((e) => e.toJson()).toList(),
        'foods': foods.map((e) => e.toJson()).toList(),
      };

  DataStore copyWith({List<Category>? categories, List<Food>? foods}) {
    return DataStore(
      categories: categories ?? this.categories,
      foods: foods ?? this.foods,
    );
  }
}
