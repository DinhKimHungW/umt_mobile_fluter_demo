import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _codeSent = false;
  bool _isLoading = false;
  bool _obscure = true;
  String? _message;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showError('Vui lòng nhập email');
      return;
    }
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.post(ApiConstants.forgotPassword,
          body: {'email': email});
      setState(() {
        _codeSent = true;
        _message = res['data']?['message'] ?? 'Mã xác nhận đã được gửi';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(_message!), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      _showError(_extractError(e));
    }
    setState(() => _isLoading = false);
  }

  Future<void> _resetPassword() async {
    final code = _codeController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    if (code.length != 6) {
      _showError('Mã xác nhận phải có 6 chữ số');
      return;
    }
    if (password.length < 8) {
      _showError('Mật khẩu tối thiểu 8 ký tự');
      return;
    }
    if (password != confirm) {
      _showError('Mật khẩu xác nhận không khớp');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ApiService.post(ApiConstants.resetPassword, body: {
        'email': _emailController.text.trim(),
        'code': code,
        'newPassword': password,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Đổi mật khẩu thành công! Hãy đăng nhập lại.'),
              backgroundColor: AppColors.success),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      _showError(_extractError(e));
    }
    setState(() => _isLoading = false);
  }

  void _showError(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppColors.accent),
      );
    }
  }

  String _extractError(dynamic e) {
    if (e is Map) return e['message'] ?? 'Có lỗi xảy ra';
    return e.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: 0.08,
            child: Image.asset(
              'assets/images/umt_background.png',
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const BoldItalicText('Quên mật khẩu',
                        fontSize: 24, color: AppColors.white),
                    const SizedBox(height: 8),
                    Text(
                      _codeSent
                          ? 'Nhập mã xác nhận và mật khẩu mới'
                          : 'Nhập email để nhận mã xác nhận',
                      style: const TextStyle(
                          color: AppColors.secondary, fontSize: 14),
                    ),
                    const SizedBox(height: 24),

                    // Email field
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      enabled: !_codeSent,
                      style: const TextStyle(color: AppColors.black),
                      decoration: InputDecoration(
                        hintText: 'Email',
                        hintStyle: const TextStyle(color: AppColors.textLight),
                        filled: true,
                        fillColor:
                            _codeSent ? AppColors.background : AppColors.white,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none),
                        suffixIcon:
                            const Icon(Icons.email, color: AppColors.textLight),
                      ),
                    ),

                    if (!_codeSent) ...[
                      const SizedBox(height: 20),
                      PillButton(
                        text: 'Gửi mã xác nhận',
                        onPressed: _sendCode,
                        backgroundColor: AppColors.white,
                        textColor: AppColors.primary,
                        width: double.infinity,
                        isLoading: _isLoading,
                      ),
                    ],

                    if (_codeSent) ...[
                      const SizedBox(height: 16),
                      TextField(
                        controller: _codeController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        style: const TextStyle(
                            color: AppColors.black,
                            fontSize: 20,
                            letterSpacing: 8),
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          hintText: '------',
                          hintStyle: const TextStyle(
                              color: AppColors.textLight, letterSpacing: 8),
                          filled: true,
                          fillColor: AppColors.white,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none),
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscure,
                        style: const TextStyle(color: AppColors.black),
                        decoration: InputDecoration(
                          hintText: 'Mật khẩu mới',
                          hintStyle:
                              const TextStyle(color: AppColors.textLight),
                          filled: true,
                          fillColor: AppColors.white,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none),
                          suffixIcon: IconButton(
                            icon: Icon(
                                _obscure
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: AppColors.textLight),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _confirmController,
                        obscureText: true,
                        style: const TextStyle(color: AppColors.black),
                        decoration: InputDecoration(
                          hintText: 'Xác nhận mật khẩu mới',
                          hintStyle:
                              const TextStyle(color: AppColors.textLight),
                          filled: true,
                          fillColor: AppColors.white,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none),
                        ),
                      ),
                      const SizedBox(height: 20),
                      PillButton(
                        text: 'Đổi mật khẩu',
                        onPressed: _resetPassword,
                        backgroundColor: AppColors.accent,
                        textColor: AppColors.white,
                        width: double.infinity,
                        isLoading: _isLoading,
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _sendCode,
                        child: const Text(
                          'Gửi lại mã xác nhận',
                          style: TextStyle(
                              color: AppColors.secondary,
                              decoration: TextDecoration.underline),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Quay lại đăng nhập',
                        style: TextStyle(
                            color: AppColors.secondary,
                            decoration: TextDecoration.underline),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
