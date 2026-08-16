import 'package:flutter/foundation.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../models/voucher_model.dart';
import '../services/api_service.dart';
import '../services/payment_service.dart';

/// Quản lý trạng thái giỏ hàng (giỏ hàng, mã giảm giá, thanh toán) -
/// đúng theo yêu cầu bài thực hành: "tạo giỏ hàng, thanh toán, giảm giá, state".
class CartProvider extends ChangeNotifier {
  final Map<int, CartItemModel> _items = {}; // key: productId
  VoucherModel? _appliedVoucher;
  bool _isCheckingOut = false;
  String? _errorMessage;

  Map<int, CartItemModel> get items => _items;
  List<CartItemModel> get itemList => _items.values.toList();
  VoucherModel? get appliedVoucher => _appliedVoucher;
  bool get isCheckingOut => _isCheckingOut;
  String? get errorMessage => _errorMessage;
  bool get isEmpty => _items.isEmpty;
  int get totalQuantity => _items.values.fold(0, (sum, e) => sum + e.quantity);

  double get subtotal =>
      _items.values.fold(0.0, (sum, e) => sum + e.subtotal);

  double get discountAmount {
    if (_appliedVoucher == null || !_appliedVoucher!.isUsable) return 0;
    final v = _appliedVoucher!;
    if (v.isPercent) {
      return subtotal * (v.discountValue / 100);
    }
    return v.discountValue.clamp(0, subtotal);
  }

  double get total => (subtotal - discountAmount).clamp(0, double.infinity);

  void addProduct(ProductModel product, {int quantity = 1}) {
    if (_items.containsKey(product.productId)) {
      _items[product.productId]!.quantity += quantity;
    } else {
      _items[product.productId] = CartItemModel(product: product, quantity: quantity);
    }
    notifyListeners();
  }

  void increment(int productId) {
    _items[productId]?.quantity += 1;
    notifyListeners();
  }

  void decrement(int productId) {
    final item = _items[productId];
    if (item == null) return;
    if (item.quantity <= 1) {
      _items.remove(productId);
    } else {
      item.quantity -= 1;
    }
    notifyListeners();
  }

  void removeProduct(int productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void applyVoucher(VoucherModel voucher) {
    _appliedVoucher = voucher;
    notifyListeners();
  }

  void removeVoucher() {
    _appliedVoucher = null;
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _appliedVoucher = null;
    notifyListeners();
  }

  /// Thực hiện thanh toán - gọi API POST /api/payments
  Future<bool> checkout({required int userId}) async {
    if (_items.isEmpty) {
      _errorMessage = 'Giỏ hàng đang trống.';
      notifyListeners();
      return false;
    }
    _isCheckingOut = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final items = _items.values
          .map((e) => {'productId': e.product.productId, 'quantity': e.quantity})
          .toList();
      final res = await PaymentService.create(
        userId: userId,
        voucherCode: _appliedVoucher?.code,
        items: items,
      );
      _isCheckingOut = false;
      if (res.success) {
        clearCart();
        notifyListeners();
        return true;
      }
      _errorMessage = res.errorMessage ?? 'Thanh toán thất bại, vui lòng thử lại.';
      notifyListeners();
      return false;
    } on ApiException catch (e) {
      _isCheckingOut = false;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }
}
