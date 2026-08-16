import 'product_model.dart';

/// Đại diện cho 1 dòng sản phẩm trong giỏ hàng (state được quản lý bởi CartProvider)
class CartItemModel {
  final ProductModel product;
  int quantity;

  CartItemModel({required this.product, this.quantity = 1});

  double get subtotal => product.price * quantity;
}
