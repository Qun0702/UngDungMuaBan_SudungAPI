import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/formatters.dart';
import '../../models/payment_model.dart';
import '../../models/voucher_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.user != null) {
        context.read<OrderProvider>().fetchOrders(auth.user!.userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Đơn hàng của tôi')),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            if (auth.user != null) {
              await context.read<OrderProvider>().fetchOrders(auth.user!.userId);
            }
          },
          child: _buildBody(orderProvider),
        ),
      ),
    );
  }

  Widget _buildBody(OrderProvider provider) {
    if (provider.isLoading && provider.orders.isEmpty) {
      return const LoadingIndicator();
    }
    if (provider.errorMessage != null && provider.orders.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 60),
          EmptyState(
            icon: Icons.wifi_off_rounded,
            title: 'Không thể tải đơn hàng',
            subtitle: provider.errorMessage,
          ),
        ],
      );
    }
    if (provider.orders.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 60),
          EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'Chưa có đơn hàng nào',
            subtitle: 'Đơn hàng của bạn sẽ xuất hiện tại đây sau khi thanh toán',
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: provider.orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, i) {
        final order = provider.orders[i];
        return _OrderCard(order: order, voucher: provider.voucherFor(order.voucherId));
      },
    );
  }
}

class _OrderCard extends StatefulWidget {
  final PaymentModel order;
  final VoucherModel? voucher;

  const _OrderCard({required this.order, this.voucher});

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  bool _expanded = false;

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'success':
      case 'done':
        return AppColors.success;
      case 'pending':
      case 'processing':
        return AppColors.warning;
      case 'cancelled':
      case 'canceled':
      case 'failed':
        return AppColors.error;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final voucher = widget.voucher;
    final color = _statusColor(order.status);
    final hiddenCount = order.details.length - 3;
    final visibleDetails = _expanded ? order.details : order.details.take(3).toList();
    final subtotal = order.details.fold<double>(0, (sum, d) => sum + d.price * d.quantity);
    final discountAmount = (subtotal - order.totalAmount).clamp(0, double.infinity);
    final hasVoucher = order.voucherId != null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Đơn hàng #${order.paymentId}',
                  style: Theme.of(context).textTheme.titleMedium),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.status.isEmpty ? 'Đang xử lý' : order.status,
                  style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(formatDate(order.orderDate), style: Theme.of(context).textTheme.bodyMedium),
          const Divider(height: 22),
          if (order.details.isNotEmpty)
            ...visibleDetails.map(
              (d) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${d.product?.name ?? 'Sản phẩm #${d.productId}'} x${d.quantity}',
                        style: Theme.of(context).textTheme.bodyMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(formatCurrency(d.price * d.quantity),
                        style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          if (hiddenCount > 0)
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Text(
                      _expanded ? 'Thu gọn' : '+ $hiddenCount sản phẩm khác',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Icon(
                      _expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          if (hasVoucher) ...[
            const Divider(height: 22),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.accentLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_offer_outlined, color: AppColors.accent, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      voucher != null ? 'Đã dùng mã: ${voucher.code}' : 'Đã dùng mã giảm giá',
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '- ${formatCurrency(discountAmount)}',
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Divider(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Tổng tiền', style: Theme.of(context).textTheme.bodyLarge),
              Text(
                formatCurrency(order.totalAmount),
                style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
