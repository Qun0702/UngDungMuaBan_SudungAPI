import 'product_model.dart';

class PaymentDetailModel {
  final int paymentDetailId;
  final int productId;
  final int quantity;
  final double price;
  final ProductModel? product;

  PaymentDetailModel({
    required this.paymentDetailId,
    required this.productId,
    required this.quantity,
    required this.price,
    this.product,
  });

  factory PaymentDetailModel.fromJson(Map<String, dynamic> json) {
    return PaymentDetailModel(
      paymentDetailId: json['paymentDetailId'] ?? 0,
      productId: json['productId'] ?? 0,
      quantity: json['quantity'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
      product: json['product'] is Map<String, dynamic>
          ? ProductModel.fromJson(json['product'])
          : null,
    );
  }
}

class PaymentModel {
  final int paymentId;
  final int userId;
  final int? voucherId;
  final DateTime? orderDate;
  final double totalAmount;
  final String status;
  final List<PaymentDetailModel> details;

  PaymentModel({
    required this.paymentId,
    required this.userId,
    this.voucherId,
    this.orderDate,
    required this.totalAmount,
    required this.status,
    this.details = const [],
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      paymentId: json['paymentId'] ?? 0,
      userId: json['userId'] ?? 0,
      voucherId: json['voucherId'],
      orderDate: json['orderDate'] != null
          ? DateTime.tryParse(json['orderDate'])
          : null,
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      status: json['status'] ?? '',
      details: (json['paymentDetails'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map((e) => PaymentDetailModel.fromJson(e))
          .toList(),
    );
  }
}
