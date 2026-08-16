import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/category_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/error_banner.dart';

/// Bottom sheet sửa danh mục (PUT /api/categories/{id}).
/// Mở bằng cách nhấn giữ (long-press) vào chip danh mục ở màn hình chính.
void showCategoryEditSheet(BuildContext context, CategoryModel category) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CategoryEditSheet(category: category),
  );
}

class _CategoryEditSheet extends StatefulWidget {
  final CategoryModel category;
  const _CategoryEditSheet({required this.category});

  @override
  State<_CategoryEditSheet> createState() => _CategoryEditSheetState();
}

class _CategoryEditSheetState extends State<_CategoryEditSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _codeCtrl = TextEditingController(text: widget.category.code);
  late final _nameCtrl = TextEditingController(text: widget.category.name);
  late final _imageCtrl = TextEditingController(text: widget.category.imageURL ?? '');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().clearSaveError();
    });
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final categoryProvider = context.read<CategoryProvider>();

    final ok = await categoryProvider.updateCategory(
      id: widget.category.categoryId,
      code: _codeCtrl.text.trim(),
      name: _nameCtrl.text.trim(),
      imageURL: _imageCtrl.text.trim().isEmpty ? null : _imageCtrl.text.trim(),
      userId: auth.user?.userId ?? widget.category.userId,
    );

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Đã cập nhật danh mục!')));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration:
                        BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Sửa danh mục', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                if (categoryProvider.saveError != null) ...[
                  ErrorBanner(message: categoryProvider.saveError!),
                  const SizedBox(height: 16),
                ],
                CustomTextField(
                  label: 'Mã danh mục',
                  controller: _codeCtrl,
                  prefixIcon: Icons.qr_code_rounded,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Vui lòng nhập mã danh mục' : null,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Tên danh mục',
                  controller: _nameCtrl,
                  prefixIcon: Icons.category_outlined,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Vui lòng nhập tên danh mục' : null,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Link ảnh (tuỳ chọn)',
                  controller: _imageCtrl,
                  prefixIcon: Icons.image_outlined,
                  hint: 'https://...',
                ),
                const SizedBox(height: 24),
                CustomButton(
                  label: 'Lưu thay đổi',
                  isLoading: categoryProvider.isSaving,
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
