import '../config/api_config.dart';
import '../models/api_response.dart';
import '../models/category_model.dart';
import 'api_service.dart';

class CategoryService {
  static Future<ApiResponse<List<CategoryModel>>> getAll({String? searchName}) async {
    final json = await ApiService.get(
      ApiConfig.categories,
      query: {'searchName': searchName},
    );
    return ApiResponse<List<CategoryModel>>.fromJson(
      json,
      (d) => (d as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map((e) => CategoryModel.fromJson(e))
          .toList(),
    );
  }

  static Future<ApiResponse<CategoryModel>> getById(int id) async {
    final json = await ApiService.get(ApiConfig.categoryById(id));
    return ApiResponse<CategoryModel>.fromJson(
      json,
      (d) => CategoryModel.fromJson(d as Map<String, dynamic>),
    );
  }

  static Future<ApiResponse<CategoryModel>> create({
    required String code,
    required String name,
    String? imageURL,
    required int userId,
  }) async {
    final json = await ApiService.post(ApiConfig.categories, body: {
      'code': code,
      'name': name,
      'imageURL': imageURL,
      'userId': userId,
    });
    return ApiResponse<CategoryModel>.fromJson(
      json,
      (d) => CategoryModel.fromJson(d as Map<String, dynamic>),
    );
  }

  static Future<ApiResponse<CategoryModel>> update({
    required int id,
    required String code,
    required String name,
    String? imageURL,
    required int userId,
  }) async {
    final json = await ApiService.put(ApiConfig.categoryById(id), body: {
      'code': code,
      'name': name,
      'imageURL': imageURL,
      'userId': userId,
    });
    return ApiResponse<CategoryModel>.fromJson(
      json,
      (d) => CategoryModel.fromJson(d as Map<String, dynamic>),
    );
  }

  static Future<ApiResponse<bool>> delete(int id) async {
    final json = await ApiService.delete(ApiConfig.categoryById(id));
    return ApiResponse<bool>.fromJson(json, (d) => d == true);
  }
}
