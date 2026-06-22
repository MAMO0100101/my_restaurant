import 'package:image_picker/image_picker.dart';

import '../models/category.dart';
import '../models/food.dart';
import 'api_service.dart';

class DataService {
  DataService._();
  static final DataService instance = DataService._();

  final _api = ApiService.instance;

  List<Category> _categories = [];
  List<Food> _foods = [];
  String? _lastError;

  List<Category> get categories => _categories;
  List<Food> get foods => _foods;
  String? get lastError => _lastError;

  Future<void> init() async {
    await refreshAll();
  }

  Future<void> refreshAll({String? categoryId, String? search}) async {
    _lastError = null;
    try {
      final results = await Future.wait([
        _api.getCategories(),
        _api.getFoods(categoryId: categoryId, search: search),
      ]);
      _categories = results[0] as List<Category>;
      _foods = results[1] as List<Food>;
    } catch (e) {
      _lastError = e.toString();
      rethrow;
    }
  }

  Future<void> refreshFoods({String? categoryId, String? search}) async {
    _lastError = null;
    try {
      _foods = await _api.getFoods(categoryId: categoryId, search: search);
    } catch (e) {
      _lastError = e.toString();
      rethrow;
    }
  }

  Future<bool> checkConnection() => _api.checkConnection();

  Future<Category> addCategory({required String name, XFile? imageFile}) async {
    final category = await _api.addCategory(name: name, imageFile: imageFile);
    await refreshAll();
    return category;
  }

  Future<Food> addFood({
    required String name,
    required String description,
    required int price,
    required String categoryId,
    XFile? imageFile,
  }) async {
    final food = await _api.addFood(
      name: name,
      description: description,
      price: price,
      categoryId: categoryId,
      imageFile: imageFile,
    );
    await refreshAll();
    return food;
  }

  Future<Food> updateFood({
    required String id,
    required String name,
    required String description,
    required int price,
    required String categoryId,
    XFile? imageFile,
  }) async {
    final food = await _api.updateFood(
      id: id,
      name: name,
      description: description,
      price: price,
      categoryId: categoryId,
      imageFile: imageFile,
    );
    await refreshAll();
    return food;
  }

  Future<void> deleteFood(String id) async {
    await _api.deleteFood(id);
    await refreshAll();
  }
}
