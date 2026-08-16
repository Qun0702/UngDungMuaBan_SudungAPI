import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/app_theme.dart';
import '../../config/formatters.dart';
import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/category_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/cart_toast.dart';
import 'product_form_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final categoryName = context.watch<CategoryProvider>().nameOf(product.categoryId);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 320,
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: _RoundIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: _RoundIconButton(
                  icon: Icons.edit_outlined,
                  onTap: () async {
                    final updated = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(builder: (_) => ProductFormScreen(product: product)),
                    );
                    if (updated == true && context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _buildImage(product),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      categoryName,
                      style: TextStyle(
                          color: AppColors.primary, fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(product.name, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 6),
                  Text('Mã sản phẩm: ${product.code}', style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(
                        formatCurrency(product.price),
                        style: const TextStyle(
                            color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 24),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: product.inStock
                              ? AppColors.success.withValues(alpha: 0.12)
                              : AppColors.error.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          product.inStock ? 'Còn ${product.quantity} sản phẩm' : 'Hết hàng',
                          style: TextStyle(
                            color: product.inStock ? AppColors.success : AppColors.error,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Divider(),
                  const SizedBox(height: 18),
                  Text('Mô tả sản phẩm', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 10),
                  Text(
                    'Sản phẩm "${product.name}" thuộc danh mục $categoryName. '
                    'Chất lượng đảm bảo, giao hàng nhanh chóng, đổi trả dễ dàng trong 7 ngày. '
                    'Hãy thêm vào giỏ hàng ngay để không bỏ lỡ ưu đãi!',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: product.inStock ? _buildBottomBar(context, product) : null,
    );
  }

  Widget _buildImage(ProductModel product) {
    final url = product.imageURL;
    if (url == null || url.isEmpty) {
      return Container(
        color: AppColors.primaryLight,
        alignment: Alignment.center,
        child: Icon(Icons.image_outlined, color: AppColors.primary, size: 64),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (c, u) => Container(color: AppColors.primaryLight),
      errorWidget: (c, u, e) => Container(
        color: AppColors.primaryLight,
        alignment: Alignment.center,
        child: Icon(Icons.broken_image_outlined, color: AppColors.primary, size: 48),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, ProductModel product) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            _buildQuantityStepper(product),
            const SizedBox(width: 14),
            Expanded(
              child: CustomButton(
                label: 'Thêm vào giỏ · ${formatCurrency(product.price * _quantity)}',
                icon: Icons.shopping_bag_outlined,
                onPressed: () {
                  context.read<CartProvider>().addProduct(product, quantity: _quantity);
                  showAddedToCartToast(
                    context,
                    productName: product.name,
                    quantity: _quantity,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityStepper(ProductModel product) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _stepperButton(Icons.remove_rounded, () {
            if (_quantity > 1) setState(() => _quantity--);
          }),
          SizedBox(
            width: 28,
            child: Text('$_quantity', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          _stepperButton(Icons.add_rounded, () {
            if (_quantity < product.quantity) setState(() => _quantity++);
          }),
        ],
      ),
    );
  }

  Widget _stepperButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Icon(icon, size: 18, color: AppColors.primary),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8),
          ],
        ),
        child: Icon(icon, size: 17, color: AppColors.textPrimary),
      ),
    );
  }
}
