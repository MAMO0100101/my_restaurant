import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

import '../config/api_config.dart';
import '../models/category.dart';
import '../models/food.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  String get _base => ApiConfig.baseUrl;

  Uri _foodUri(String id) => Uri.parse('$_base/api/foods').replace(
        queryParameters: {'id': id},
      );

  Future<bool> checkConnection() async {
    try {
      final res = await http.get(Uri.parse('$_base/api/health')).timeout(
        const Duration(seconds: 10),
      );
      if (res.statusCode != 200) return false;
      final body = jsonDecode(res.body);
      return body is Map && body['status'] == 'ok';
    } catch (_) {
      return false;
    }
  }

  Future<List<Category>> getCategories() async {
    final res = await _get('$_base/api/categories');
    final list = jsonDecode(res.body) as List;
    return list.map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Food>> getFoods({String? categoryId, String? search}) async {
    final params = <String, String>{};
    if (categoryId != null && categoryId.isNotEmpty) {
      params['categoryId'] = categoryId;
    }
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }

    final uri = Uri.parse('$_base/api/foods').replace(queryParameters: params);
    final res = await _get(uri.toString());
    final list = jsonDecode(res.body) as List;
    return list.map((e) => Food.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<http.MultipartFile?> _buildImagePart(XFile? picked) async {
    if (picked == null) return null;

    List<int> bytes;
    try {
      bytes = await picked.readAsBytes();
    } catch (_) {
      if (picked.path.isEmpty) return null;
      final file = File(picked.path);
      if (!await file.exists()) return null;
      bytes = await file.readAsBytes();
    }

    if (bytes.isEmpty) return null;

    final originalName = picked.name.isNotEmpty ? picked.name : p.basename(picked.path);
    final ext = p.extension(originalName).toLowerCase();
    final filename =
        'upload_${DateTime.now().millisecondsSinceEpoch}${ext.isEmpty ? '.jpg' : ext}';

    String subtype = 'jpeg';
    if (ext == '.png') subtype = 'png';
    if (ext == '.webp') subtype = 'webp';
    if (ext == '.gif') subtype = 'gif';

    return http.MultipartFile.fromBytes(
      'image',
      bytes,
      filename: filename,
      contentType: MediaType('image', subtype),
    );
  }

  Future<Category> addCategory({required String name, XFile? imageFile}) async {
    final request = http.MultipartRequest('POST', Uri.parse('$_base/api/categories'));
    request.fields['name'] = name;
    final image = await _buildImagePart(imageFile);
    if (image != null) request.files.add(image);

    final streamed = await request.send().timeout(const Duration(seconds: 60));
    final res = await http.Response.fromStream(streamed);
    _throwIfError(res);
    return Category.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<Food> addFood({
    required String name,
    required String description,
    required int price,
    required String categoryId,
    XFile? imageFile,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$_base/api/foods'));
    request.fields['name'] = name;
    request.fields['description'] = description;
    request.fields['price'] = price.toString();
    request.fields['categoryId'] = categoryId;
    final image = await _buildImagePart(imageFile);
    if (image != null) request.files.add(image);

    final streamed = await request.send().timeout(const Duration(seconds: 60));
    final res = await http.Response.fromStream(streamed);
    _throwIfError(res);
    return Food.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<Food> updateFood({
    required String id,
    required String name,
    required String description,
    required int price,
    required String categoryId,
    XFile? imageFile,
  }) async {
    final request = http.MultipartRequest('PUT', _foodUri(id));
    request.fields['name'] = name;
    request.fields['description'] = description;
    request.fields['price'] = price.toString();
    request.fields['categoryId'] = categoryId;
    final image = await _buildImagePart(imageFile);
    if (image != null) request.files.add(image);

    final streamed = await request.send().timeout(const Duration(seconds: 60));
    final res = await http.Response.fromStream(streamed);
    _throwIfError(res);
    return Food.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> deleteFood(String id) async {
    final res = await http.delete(_foodUri(id)).timeout(const Duration(seconds: 15));
    _throwIfError(res);
  }

  Future<http.Response> _get(String url) async {
    final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 15));
    _throwIfError(res);
    return res;
  }

  void _throwIfError(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) return;

    String message = 'هەڵەی پەیوەندی (${res.statusCode})';
    try {
      final body = jsonDecode(res.body);
      if (body is Map && body['error'] != null) {
        message = body['error'].toString();
      }
    } catch (_) {
      if (res.body.isNotEmpty && res.body.length < 300 && !res.body.contains('<html')) {
        message = res.body;
      }
    }
    throw ApiException(message);
  }
}
