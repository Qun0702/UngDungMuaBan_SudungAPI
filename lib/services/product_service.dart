import '../config/api_config.dart';
import '../models/api_response.dart';
import '../models/product_model.dart';
import 'api_service.dart';

class ProductService {
  static Future<ApiResponse<List<ProductModel>>> getAll({
    String? searchName,
    int? categoryId,
  }) async {
    final json = await ApiService.get(ApiConfig.products, query: {
      'searchName': searchName,
      if (categoryId != null && categoryId != 0) 'categoryId': categoryId,
    });
    return ApiResponse<List<ProductModel>>.fromJson(
      json,
      (d) => (d as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map((e) => ProductModel.fromJson(e))
          .toList(),
    );
  }

  static Future<ApiResponse<ProductModel>> getById(int id) async {
    final json = await ApiService.get(ApiConfig.productById(id));
    return ApiResponse<ProductModel>.fromJson(
      json,
      (d) => ProductModel.fromJson(d as Map<String, dynamic>),
    );
  }

  static Future<ApiResponse<ProductModel>> create({
    required String code,
    required String name,
    required int categoryId,
    required double price,
    required int quantity,
    String? imageURL,
    required int userId,
  }) async {
    final json = await ApiService.post(ApiConfig.products, body: {
      'code': code,
      'name': name,
      'categoryId': categoryId,
      'price': price,
      'quantity': quantity,
      'imageURL': imageURL,
      'userId': userId,
    });
    return ApiResponse<ProductModel>.fromJson(
      json,
      (d) => ProductModel.fromJson(d as Map<String, dynamic>),
    );
  }

  static Future<ApiResponse<ProductModel>> update({
    required int id,
    required String code,
    required String name,
    required int categoryId,
    required double price,
    required int quantity,
    String? imageURL,
    required int userId,
  }) async {
    final json = await ApiService.put(ApiConfig.productById(id), body: {
      'code': code,
      'name': name,
      'categoryId': categoryId,
      'price': price,
      'quantity': quantity,
      'imageURL': imageURL,
      'userId': userId,
    });
    return ApiResponse<ProductModel>.fromJson(
      json,
      (d) => ProductModel.fromJson(d as Map<String, dynamic>),
    );
  }

  static Future<ApiResponse<bool>> delete(int id) async {
    final json = await ApiService.delete(ApiConfig.productById(id));
    return ApiResponse<bool>.fromJson(json, (d) => d == true);
  }
}
