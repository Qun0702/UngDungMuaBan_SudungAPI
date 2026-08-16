import '../config/api_config.dart';
import '../models/api_response.dart';
import '../models/payment_model.dart';
import 'api_service.dart';

class PaymentService {
  /// Thực hiện thanh toán / tạo đơn hàng
  static Future<ApiResponse<PaymentModel>> create({
    required int userId,
    String? voucherCode,
    required List<Map<String, dynamic>> items, // [{productId, quantity}]
  }) async {
    final json = await ApiService.post(ApiConfig.payments, body: {
      'userId': userId,
      'voucherCode': voucherCode ?? '',
      'items': items,
    });
    return ApiResponse<PaymentModel>.fromJson(
      json,
      (d) => PaymentModel.fromJson(d as Map<String, dynamic>),
    );
  }

  /// Lấy lịch sử đơn hàng của người dùng
  static Future<ApiResponse<List<PaymentModel>>> getByUser(int userId) async {
    final json = await ApiService.get(ApiConfig.paymentsByUser(userId));
    return ApiResponse<List<PaymentModel>>.fromJson(
      json,
      (d) => (d as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map((e) => PaymentModel.fromJson(e))
          .toList(),
    );
  }
}
