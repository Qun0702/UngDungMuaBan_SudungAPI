import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../screens/cart/cart_screen.dart';

/// Hiển thị thông báo "đã thêm vào giỏ hàng" dùng chung cho toàn app.
///
/// - Cho phép bấm trực tiếp vào cả thông báo (không chỉ nút hành động) để mở giỏ hàng.
/// - Nếu người dùng bấm thêm sản phẩm khác trong lúc thông báo đang hiển thị,
///   thông báo cũ được thay thế NGAY LẬP TỨC thay vì xếp hàng chờ hiện lần lượt.
void showAddedToCartToast(
  BuildContext context, {
  required String productName,
  required int quantity,
}) {
  final messenger = ScaffoldMessenger.of(context);

  // Xoá hết thông báo cũ (đang hiện + đang xếp hàng) để thông báo mới hiện ra ngay lập tức.
  messenger.clearSnackBars();

  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 3),
      content: InkWell(
        onTap: () {
          messenger.hideCurrentSnackBar();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CartScreen()),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Đã thêm $quantity "$productName" vào giỏ hàng',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_bag_outlined, size: 15, color: AppColors.primaryLight),
                  const SizedBox(width: 6),
                  Text(
                    'Xem giỏ hàng',
                    style: TextStyle(
                      color: AppColors.primaryLight,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.primaryLight,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}