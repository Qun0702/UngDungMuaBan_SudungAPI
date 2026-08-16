import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/voucher_provider.dart';
import '../../models/voucher_model.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/error_banner.dart';
import '../home/main_navigation.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.user != null) {
        context.read<VoucherProvider>().fetchMyVouchers(auth.user!.userId);
      }
    });
  }

  Future<void> _confirmCheckout() async {
    final auth = context.read<AuthProvider>();
    final cart = context.read<CartProvider>();
    if (auth.user == null) return;

    final ok = await cart.checkout(userId: auth.user!.userId);
    if (!mounted) return;
    if (ok) {
      _showSuccessDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
              child: Icon(Icons.check_rounded, color: AppColors.primary, size: 36),
            ),
            const SizedBox(height: 16),
            Text('Đặt hàng thành công!', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Đơn hàng của bạn đã được ghi nhận. Cảm ơn bạn đã mua sắm tại BuyNest!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            CustomButton(
              label: 'Về trang chủ',
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const MainNavigation()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final voucherProvider = context.watch<VoucherProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Thanh toán')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _sectionTitle(context, 'Người nhận'),
            const SizedBox(height: 10),
            _infoCard(
              icon: Icons.person_outline_rounded,
              title: auth.user?.fullname ?? '',
              subtitle: auth.user?.city ?? 'Chưa cập nhật địa chỉ',
            ),
            const SizedBox(height: 24),
            _sectionTitle(context, 'Sản phẩm (${cart.totalQuantity})'),
            const SizedBox(height: 10),
            ...cart.itemList.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('${item.product.name} x${item.quantity}',
                            style: Theme.of(context).textTheme.bodyLarge, overflow: TextOverflow.ellipsis),
                      ),
                      Text(formatCurrency(item.subtotal), style: Theme.of(context).textTheme.bodyLarge),
                    ],
                  ),
                )),
            const SizedBox(height: 20),
            _sectionTitle(context, 'Mã giảm giá'),
            const SizedBox(height: 10),
            _buildVoucherSection(voucherProvider, cart),
            const SizedBox(height: 24),
            _sectionTitle(context, 'Chi tiết thanh toán'),
            const SizedBox(height: 10),
            _summaryRow(context, 'Tạm tính', formatCurrency(cart.subtotal)),
            _summaryRow(context, 'Giảm giá', '- ${formatCurrency(cart.discountAmount)}',
                color: AppColors.success),
            const Divider(height: 24),
            _summaryRow(context, 'Tổng thanh toán', formatCurrency(cart.total), isBold: true),
            const SizedBox(height: 20),
            if (cart.errorMessage != null) ...[
              ErrorBanner(message: cart.errorMessage!),
              const SizedBox(height: 16),
            ],
            CustomButton(
              label: 'Xác nhận đặt hàng · ${formatCurrency(cart.total)}',
              isLoading: cart.isCheckingOut,
              onPressed: _confirmCheckout,
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildVoucherSection(VoucherProvider voucherProvider, CartProvider cart) {
    if (voucherProvider.isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: SizedBox(
            height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)),
      );
    }
    final usable = voucherProvider.usableVouchers;
    if (usable.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: const Row(
          children: [
            Icon(Icons.local_offer_outlined, color: AppColors.textHint, size: 18),
            SizedBox(width: 10),
            Expanded(
              child: Text('Bạn chưa có mã giảm giá khả dụng',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            ),
          ],
        ),
      );
    }

    return Column(
      children: usable.map((v) => _voucherTile(v, cart)).toList(),
    );
  }

  Widget _voucherTile(VoucherModel voucher, CartProvider cart) {
    final selected = cart.appliedVoucher?.voucherId == voucher.voucherId;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          if (selected) {
            cart.removeVoucher();
          } else {
            cart.applyVoucher(voucher);
          }
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryLight : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? AppColors.primary : AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(voucher.label,
                    style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 13)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text('Mã: ${voucher.code}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
              ),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: selected ? AppColors.primary : AppColors.textHint,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) =>
      Text(title, style: Theme.of(context).textTheme.titleMedium);

  Widget _infoCard({required IconData icon, required String title, required String subtitle}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(BuildContext context, String label, String value,
      {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(
            value,
            style: isBold
                ? Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.accent)
                : Theme.of(context).textTheme.bodyLarge?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
