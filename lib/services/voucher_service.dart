import '../config/api_config.dart';
import '../models/api_response.dart';
import '../models/voucher_model.dart';
import 'api_service.dart';

class VoucherService {
  static Future<ApiResponse<List<VoucherModel>>> getByUser(int userId) async {
    final json = await ApiService.get(ApiConfig.vouchersByUser(userId));
    return ApiResponse<List<VoucherModel>>.fromJson(
      json,
      (d) => (d as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map((e) => VoucherModel.fromJson(e))
          .toList(),
    );
  }

  static Future<ApiResponse<VoucherModel>> getById(int id) async {
    final json = await ApiService.get(ApiConfig.voucherById(id));
    return ApiResponse<VoucherModel>.fromJson(
      json,
      (d) => VoucherModel.fromJson(d as Map<String, dynamic>),
    );
  }

  static Future<ApiResponse<VoucherModel>> create({
    required String code,
    required double discountValue,
    required bool isPercent,
    required int userId,
    bool isActive = true,
  }) async {
    final json = await ApiService.post(ApiConfig.vouchers, body: {
      'code': code,
      'discountValue': discountValue,
      'isPercent': isPercent,
      'userId': userId,
      'isActive': isActive,
    });
    return ApiResponse<VoucherModel>.fromJson(
      json,
      (d) => VoucherModel.fromJson(d as Map<String, dynamic>),
    );
  }

  static Future<ApiResponse<bool>> delete(int id) async {
    final json = await ApiService.delete(ApiConfig.voucherById(id));
    return ApiResponse<bool>.fromJson(json, (d) => d == true);
  }

  static Future<ApiResponse<bool>> setStatus(int id, bool isActive) async {
    final json = await ApiService.put(
      ApiConfig.voucherStatus(id),
      query: {'isActive': isActive},
    );
    return ApiResponse<bool>.fromJson(json, (d) => d == true);
  }
}
