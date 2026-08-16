import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/error_banner.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.forgotPassword(_emailCtrl.text.trim());
    if (!mounted) return;
    if (ok) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Quên mật khẩu')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: _sent ? _buildSuccess(context) : _buildForm(context, auth),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, AuthProvider auth) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.lock_reset_rounded, color: AppColors.primary, size: 30),
          ),
          const SizedBox(height: 20),
          Text('Khôi phục mật khẩu', style: Theme.of(context).textTheme.displayLarge),
          const SizedBox(height: 8),
          Text(
            'Nhập email đã đăng ký, hệ thống sẽ gửi hướng dẫn khôi phục mật khẩu cho bạn.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 28),
          if (auth.errorMessage != null) ...[
            ErrorBanner(message: auth.errorMessage!),
            const SizedBox(height: 16),
          ],
          CustomTextField(
            label: 'Email',
            controller: _emailCtrl,
            hint: 'you@huflit.edu.vn',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.mail_outline_rounded,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Vui lòng nhập email';
              if (!v.contains('@')) return 'Email không hợp lệ';
              return null;
            },
          ),
          const SizedBox(height: 28),
          CustomButton(label: 'Gửi yêu cầu', isLoading: auth.isLoading, onPressed: _submit),
        ],
      ),
    );
  }

  Widget _buildSuccess(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 40),
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
          child: Icon(Icons.mark_email_read_rounded, color: AppColors.primary, size: 38),
        ),
        const SizedBox(height: 22),
        Text('Đã gửi yêu cầu!', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 10),
        Text(
          'Vui lòng kiểm tra email ${_emailCtrl.text} để lấy mật khẩu mới.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 28),
        CustomButton(
          label: 'Quay lại đăng nhập',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
