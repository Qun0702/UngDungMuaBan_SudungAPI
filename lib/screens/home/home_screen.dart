import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/cart_provider.dart';
import '../../models/product_model.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/product_card.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/cart_toast.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';
import 'category_edit_sheet.dart';
import '../cart/cart_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitial());
  }

  Future<void> _loadInitial() async {
    await context.read<CategoryProvider>().fetchCategories();
    if (!mounted) return;
    await context.read<ProductProvider>().fetchProducts();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final categoryProvider = context.watch<CategoryProvider>();
    final productProvider = context.watch<ProductProvider>();
    // Chỉ hiện sản phẩm thuộc về tài khoản đang đăng nhập (theo userId),
    // ẩn sản phẩm của các user khác (vd userId 0).
    final myProducts = auth.user == null
        ? productProvider.products
        : productProvider.products.where((p) => p.userId == auth.user!.userId).toList();
    // Tương tự cho danh mục - chỉ hiện danh mục do chính tài khoản này tạo.
    final myCategories = auth.user == null
        ? categoryProvider.categories
        : categoryProvider.categories.where((c) => c.userId == auth.user!.userId).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ProductFormScreen()),
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            await context.read<CategoryProvider>().fetchCategories();
            if (!context.mounted) return;
            await context.read<ProductProvider>().fetchProducts(
                categoryId: productProvider.selectedCategoryId);
          },
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context, auth),
                      const SizedBox(height: 18),
                      _buildSearchBar(),
                      const SizedBox(height: 20),
                      _buildHeroBanner(context),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Danh mục', style: Theme.of(context).textTheme.titleLarge),
                          Text(
                            'Giữ để sửa',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppColors.textHint),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 42,
                  child: categoryProvider.isLoading
                      ? const SizedBox()
                      : ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          children: [
                            CategoryChip(
                              label: 'Tất cả',
                              selected: productProvider.selectedCategoryId == 0,
                              onTap: () => context.read<ProductProvider>().selectCategory(0),
                            ),
                            const SizedBox(width: 8),
                            ...myCategories.map(
                              (c) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: CategoryChip(
                                  label: c.name,
                                  selected: productProvider.selectedCategoryId == c.categoryId,
                                  onTap: () =>
                                      context.read<ProductProvider>().selectCategory(c.categoryId),
                                  onLongPress: () => showCategoryEditSheet(context, c),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
                sliver: SliverToBoxAdapter(
                  child: Text('Sản phẩm nổi bật', style: Theme.of(context).textTheme.titleLarge),
                ),
              ),
              _buildProductGrid(productProvider, myProducts),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AuthProvider auth) {
    return Row(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ProfileScreen()),
          ),
          child: CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.primaryLight,
            backgroundImage: auth.localAvatarPath != null
                ? FileImage(File(auth.localAvatarPath!))
                : (auth.user?.imageURL != null && auth.user!.imageURL!.isNotEmpty)
                    ? NetworkImage(auth.user!.imageURL!) as ImageProvider
                    : null,
            child: (auth.localAvatarPath == null &&
                    (auth.user?.imageURL == null || auth.user!.imageURL!.isEmpty))
                ? Icon(Icons.person_rounded, color: AppColors.primary)
                : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Xin chào 👋', style: Theme.of(context).textTheme.bodyMedium),
              Text(
                auth.user?.fullname ?? 'Khách',
                style: Theme.of(context).textTheme.titleLarge,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchCtrl,
      onSubmitted: (v) => context.read<ProductProvider>().search(v.trim()),
      decoration: InputDecoration(
        hintText: 'Tìm sản phẩm bạn muốn mua...',
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textHint),
        suffixIcon: IconButton(
          icon: Icon(Icons.tune_rounded, color: AppColors.primary),
          onPressed: () => context.read<ProductProvider>().search(_searchCtrl.text.trim()),
        ),
      ),
    );
  }

  Widget _buildHeroBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColors.heroGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -18,
            top: -18,
            child: Icon(Icons.shopping_bag_rounded,
                size: 110, color: Colors.white.withValues(alpha: 0.12)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ưu đãi hôm nay',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20),
              ),
              const SizedBox(height: 6),
              Text(
                'Sử dụng mã giảm giá của bạn khi\nthanh toán để tiết kiệm hơn',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.92), fontSize: 12.5, height: 1.4),
              ),
              const SizedBox(height: 14),
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Xem giỏ hàng',
                    style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w800, fontSize: 12.5),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductGrid(ProductProvider productProvider, List<ProductModel> products) {
    if (productProvider.isLoading) {
      return const SliverToBoxAdapter(
        child: Padding(padding: EdgeInsets.only(top: 60), child: LoadingIndicator()),
      );
    }
    if (productProvider.errorMessage != null) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 40),
          child: EmptyState(
            icon: Icons.wifi_off_rounded,
            title: 'Không thể tải sản phẩm',
            subtitle: productProvider.errorMessage,
          ),
        ),
      );
    }
    if (products.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.only(top: 40),
          child: EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Chưa có sản phẩm nào',
            subtitle: 'Hãy thử chọn danh mục khác',
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.66,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, i) {
            final product = products[i];
            return ProductCard(
              product: product,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
              ),
              onAddToCart: () {
                context.read<CartProvider>().addProduct(product);
                showAddedToCartToast(
                  context,
                  productName: product.name,
                  quantity: 1,
                );
              },
            );
          },
          childCount: products.length,
        ),
      ),
    );
  }
}