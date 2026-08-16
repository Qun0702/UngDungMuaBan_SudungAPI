import '../config/formatters.dart';

class VoucherModel {
  final int voucherId;
  final String code;
  final double discountValue;
  final bool isPercent;
  final bool isUsed;
  final bool isActive;
  final int userId;

  VoucherModel({
    required this.voucherId,
    required this.code,
    required this.discountValue,
    required this.isPercent,
    required this.isUsed,
    required this.isActive,
    required this.userId,
  });

  factory VoucherModel.fromJson(Map<String, dynamic> json) {
    return VoucherModel(
      voucherId: json['voucherId'] ?? 0,
      code: json['code'] ?? '',
      discountValue: (json['discountValue'] ?? 0).toDouble(),
      isPercent: json['isPercent'] ?? false,
      isUsed: json['isUsed'] ?? false,
      isActive: json['isActive'] ?? false,
      userId: json['userId'] ?? 0,
    );
  }

  String get label => isPercent
      ? '-${discountValue.toStringAsFixed(0)}%'
      : '-${formatThousands(discountValue)}đ';

  bool get isUsable => isActive && !isUsed;
}
