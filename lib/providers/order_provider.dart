import 'package:flutter/foundation.dart';
import '../models/payment_model.dart';
import '../models/voucher_model.dart';
import '../services/api_service.dart';
import '../services/payment_service.dart';
import '../services/voucher_service.dart';

class OrderProvider extends ChangeNotifier {
  List<PaymentModel> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;
  final Map<int, VoucherModel> _voucherCache = {};

  List<PaymentModel> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Trả về thông tin voucher (nếu đã tải xong) đã dùng cho một đơn hàng.
  VoucherModel? voucherFor(int? voucherId) =>
      voucherId == null ? null : _voucherCache[voucherId];

  Future<void> fetchOrders(int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await PaymentService.getByUser(userId);
      if (res.success) {
        _orders = (res.data ?? [])
          ..sort((a, b) => (b.orderDate ?? DateTime(0)).compareTo(a.orderDate ?? DateTime(0)));
        await _fetchMissingVouchers();
      } else {
        _errorMessage = res.errorMessage ?? 'Không thể tải lịch sử đơn hàng.';
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchMissingVouchers() async {
    final idsToFetch = _orders
        .map((o) => o.voucherId)
        .whereType<int>()
        .toSet()
        .where((id) => !_voucherCache.containsKey(id));

    for (final id in idsToFetch) {
      try {
        final res = await VoucherService.getById(id);
        if (res.success && res.data != null) {
          _voucherCache[id] = res.data!;
        }
      } catch (_) {
        // Bỏ qua lỗi tải voucher lẻ - đơn hàng vẫn hiển thị bình thường,
        // chỉ là không kèm chi tiết mã giảm giá.
      }
    }
  }

  void clear() {
    _orders = [];
    _voucherCache.clear();
    notifyListeners();
  }
}
