import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/error_banner.dart';

/// Màn hình dùng chung để THÊM (product == null) hoặc SỬA (product != null)
/// một sản phẩm. Gọi ProductProvider.createProduct (POST) hoặc
/// ProductProvider.updateProduct (PUT /api/products/{id}).
class ProductFormScreen extends StatefulWidget {
  final ProductModel? product;

  const ProductFormScreen({super.key, this.product});

  bool get isEditing => product != null;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _codeCtrl = TextEditingController(text: widget.product?.code ?? '');
  late final _nameCtrl = TextEditingController(text: widget.product?.name ?? '');
  late final _priceCtrl =
      TextEditingController(text: widget.product?.price.toStringAsFixed(0) ?? '');
  late final _quantityCtrl =
      TextEditingController(text: widget.product?.quantity.toString() ?? '');
  late final _imageCtrl = TextEditingController(text: widget.product?.imageURL ?? '');
  int? _categoryId;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.product?.categoryId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().clearSaveError();
      final auth = context.read<AuthProvider>();
      final categories = context
          .read<CategoryProvider>()
          .categories
          .where((c) => auth.user == null || c.userId == auth.user!.userId)
          .toList();
      if (_categoryId == null && categories.isNotEmpty) {
        setState(() => _categoryId = categories.first.categoryId);
      }
    });
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _quantityCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Vui lòng chọn danh mục')));
      return;
    }

    final auth = context.read<AuthProvider>();
    final productProvider = context.read<ProductProvider>();
    final userId = auth.user?.userId ?? 0;

    final ok = widget.isEditing
        ? await productProvider.updateProduct(
            id: widget.product!.productId,
            code: _codeCtrl.text.trim(),
            name: _nameCtrl.text.trim(),
            categoryId: _categoryId!,
            price: double.tryParse(_priceCtrl.text.trim()) ?? 0,
            quantity: int.tryParse(_quantityCtrl.text.trim()) ?? 0,
            imageURL: _imageCtrl.text.trim().isEmpty ? null : _imageCtrl.text.trim(),
            userId: userId,
          )
        : await productProvider.createProduct(
            code: _codeCtrl.text.trim(),
            name: _nameCtrl.text.trim(),
            categoryId: _categoryId!,
            price: double.tryParse(_priceCtrl.text.trim()) ?? 0,
            quantity: int.tryParse(_quantityCtrl.text.trim()) ?? 0,
            imageURL: _imageCtrl.text.trim().isEmpty ? null : _imageCtrl.text.trim(),
            userId: userId,
          );

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.isEditing ? 'Đã cập nhật sản phẩm!' : 'Đã thêm sản phẩm!')),
      );
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final auth = context.watch<AuthProvider>();
    final categories = context
        .watch<CategoryProvider>()
        .categories
        .where((c) => auth.user == null || c.userId == auth.user!.userId)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(widget.isEditing ? 'Sửa sản phẩm' : 'Thêm sản phẩm')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (productProvider.saveError != null) ...[
                  ErrorBanner(message: productProvider.saveError!),
                  const SizedBox(height: 16),
                ],
                CustomTextField(
                  label: 'Mã sản phẩm',
                  controller: _codeCtrl,
                  prefixIcon: Icons.qr_code_rounded,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Vui lòng nhập mã sản phẩm' : null,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Tên sản phẩm',
                  controller: _nameCtrl,
                  prefixIcon: Icons.shopping_bag_outlined,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Vui lòng nhập tên sản phẩm' : null,
                ),
                const SizedBox(height: 16),
                Text('Danh mục', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: categories.any((c) => c.categoryId == _categoryId) ? _categoryId : null,
                      isExpanded: true,
                      hint: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text('Chọn danh mục'),
                      ),
                      items: categories
                          .map((c) => DropdownMenuItem(
                                value: c.categoryId,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: Text(c.name),
                                ),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _categoryId = v),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Giá (VNĐ)',
                  controller: _priceCtrl,
                  prefixIcon: Icons.sell_outlined,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Vui lòng nhập giá';
                    if (double.tryParse(v.trim()) == null) return 'Giá không hợp lệ';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Số lượng',
                  controller: _quantityCtrl,
                  prefixIcon: Icons.inventory_2_outlined,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Vui lòng nhập số lượng';
                    if (int.tryParse(v.trim()) == null) return 'Số lượng không hợp lệ';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Link ảnh (tuỳ chọn)',
                  controller: _imageCtrl,
                  prefixIcon: Icons.image_outlined,
                  hint: 'https://...',
                ),
                const SizedBox(height: 28),
                CustomButton(
                  label: widget.isEditing ? 'Lưu thay đổi' : 'Thêm sản phẩm',
                  isLoading: productProvider.isSaving,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
