import 'package:flutter/foundation.dart';
import '../models/voucher_model.dart';
import '../services/api_service.dart';
import '../services/voucher_service.dart';

class VoucherProvider extends ChangeNotifier {
  List<VoucherModel> _vouchers = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<VoucherModel> get vouchers => _vouchers;
  List<VoucherModel> get usableVouchers =>
      _vouchers.where((v) => v.isUsable).toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchMyVouchers(int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await VoucherService.getByUser(userId);
      if (res.success) {
        _vouchers = res.data ?? [];
      } else {
        _errorMessage = res.errorMessage ?? 'Không thể tải mã giảm giá.';
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _vouchers = [];
    notifyListeners();
  }
}
