import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/error_banner.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _fullnameCtrl =
      TextEditingController(text: context.read<AuthProvider>().user?.fullname ?? '');
  late final _cityCtrl = TextEditingController(text: context.read<AuthProvider>().user?.city ?? '');
  late final _studentCodeCtrl =
      TextEditingController(text: context.read<AuthProvider>().user?.studentCode ?? '');
  bool? _gender;

  @override
  void initState() {
    super.initState();
    _gender = context.read<AuthProvider>().user?.gender;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().clearError();
    });
  }

  @override
  void dispose() {
    _fullnameCtrl.dispose();
    _cityCtrl.dispose();
    _studentCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.updateProfile(
      fullname: _fullnameCtrl.text.trim(),
      gender: _gender,
      studentCode: _studentCodeCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Đã cập nhật thông tin!')));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Chỉnh sửa thông tin')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (auth.errorMessage != null) ...[
                  ErrorBanner(message: auth.errorMessage!),
                  const SizedBox(height: 16),
                ],
                CustomTextField(
                  label: 'Họ và tên',
                  controller: _fullnameCtrl,
                  prefixIcon: Icons.badge_outlined,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Vui lòng nhập họ tên' : null,
                ),
                const SizedBox(height: 16),
                Text('Giới tính', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<bool?>(
                      value: _gender,
                      isExpanded: true,
                      hint: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text('Chưa chọn'),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: true,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text('Nam'),
                          ),
                        ),
                        DropdownMenuItem(
                          value: false,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text('Nữ'),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => _gender = v),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'MSSV',
                  controller: _studentCodeCtrl,
                  prefixIcon: Icons.school_outlined,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Thành phố',
                  controller: _cityCtrl,
                  prefixIcon: Icons.location_city_outlined,
                ),
                const SizedBox(height: 28),
                CustomButton(label: 'Lưu thay đổi', isLoading: auth.isLoading, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
