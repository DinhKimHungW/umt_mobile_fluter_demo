import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscure = true;
  bool _obscureConfirm = true;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateName(String value) {
    if (value.isEmpty) return 'Vui lòng nhập họ tên';
    if (value.length < 2) return 'Họ tên phải có ít nhất 2 ký tự';
    return null;
  }

  String? _validateEmail(String value) {
    if (value.isEmpty) return 'Vui lòng nhập email';
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@(st\.)?umt\.edu\.vn$');
    if (!emailRegex.hasMatch(value)) {
      return 'Chỉ cho phép email @umt.edu.vn hoặc @st.umt.edu.vn';
    }
    return null;
  }

  String? _validatePassword(String value) {
    if (value.isEmpty) return 'Vui lòng nhập mật khẩu';
    final errors = <String>[];
    if (value.length < 8) errors.add('tối thiểu 8 ký tự');
    if (!RegExp(r'[a-z]').hasMatch(value)) errors.add('1 chữ thường (a-z)');
    if (!RegExp(r'[A-Z]').hasMatch(value)) errors.add('1 chữ hoa (A-Z)');
    if (!RegExp(r'[0-9]').hasMatch(value)) errors.add('1 chữ số (0-9)');
    if (!RegExp(r'[^a-zA-Z0-9]').hasMatch(value)) {
      errors.add('1 ký tự đặc biệt (!@#\$...)');
    }
    if (errors.isNotEmpty) return 'Mật khẩu cần: ${errors.join(", ")}';
    return null;
  }

  bool _validateAll() {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    setState(() {
      _nameError = _validateName(name);
      _emailError = _validateEmail(email);
      _passwordError = _validatePassword(password);
      _confirmError = confirm.isEmpty
          ? 'Vui lòng xác nhận mật khẩu'
          : (confirm != password ? 'Mật khẩu xác nhận không khớp' : null);
    });

    return _nameError == null &&
        _emailError == null &&
        _passwordError == null &&
        _confirmError == null;
  }

  Future<void> _register() async {
    if (!_validateAll()) return;

    final auth = context.read<AuthProvider>();
    final success = await auth.register(
      _emailController.text.trim(),
      _passwordController.text,
      _nameController.text.trim(),
    );
    if (success && mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(auth.error ?? 'Đăng ký thất bại'),
            backgroundColor: AppColors.accent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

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
                    const BoldItalicText('Đăng ký',
                        fontSize: 28, color: AppColors.white),
                    const SizedBox(height: 8),
                    const Text(
                      'Sử dụng email UMT của bạn',
                      style:
                          TextStyle(color: AppColors.secondary, fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _nameController,
                      style: const TextStyle(color: AppColors.black),
                      onChanged: (_) {
                        if (_nameError != null) {
                          setState(() => _nameError =
                              _validateName(_nameController.text.trim()));
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Họ và tên *',
                        hintStyle: const TextStyle(color: AppColors.textLight),
                        filled: true,
                        fillColor: AppColors.white,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none),
                        suffixIcon: const Icon(Icons.person_outline,
                            color: AppColors.black),
                        errorText: _nameError,
                        errorStyle: const TextStyle(
                            color: AppColors.secondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(color: AppColors.black),
                      onChanged: (_) {
                        if (_emailError != null) {
                          setState(() => _emailError =
                              _validateEmail(_emailController.text.trim()));
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Email (@umt.edu.vn) *',
                        hintStyle: const TextStyle(color: AppColors.textLight),
                        filled: true,
                        fillColor: AppColors.white,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none),
                        suffixIcon: const Icon(Icons.email_outlined,
                            color: AppColors.black),
                        errorText: _emailError,
                        errorStyle: const TextStyle(
                            color: AppColors.secondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscure,
                      style: const TextStyle(color: AppColors.black),
                      onChanged: (_) {
                        if (_passwordError != null) {
                          setState(() => _passwordError =
                              _validatePassword(_passwordController.text));
                        }
                        if (_confirmError != null &&
                            _confirmPasswordController.text.isNotEmpty) {
                          setState(() => _confirmError =
                              _confirmPasswordController.text !=
                                      _passwordController.text
                                  ? 'Mật khẩu xác nhận không khớp'
                                  : null);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Mật khẩu *',
                        hintStyle: const TextStyle(color: AppColors.textLight),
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
                              color: AppColors.black),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                        errorText: _passwordError,
                        errorMaxLines: 3,
                        errorStyle: const TextStyle(
                            color: AppColors.secondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirm,
                      style: const TextStyle(color: AppColors.black),
                      onChanged: (_) {
                        if (_confirmError != null) {
                          setState(() => _confirmError =
                              _confirmPasswordController.text !=
                                      _passwordController.text
                                  ? 'Mật khẩu xác nhận không khớp'
                                  : null);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Xác nhận mật khẩu *',
                        hintStyle: const TextStyle(color: AppColors.textLight),
                        filled: true,
                        fillColor: AppColors.white,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none),
                        suffixIcon: IconButton(
                          icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: AppColors.black),
                          onPressed: () => setState(
                              () => _obscureConfirm = !_obscureConfirm),
                        ),
                        errorText: _confirmError,
                        errorStyle: const TextStyle(
                            color: AppColors.secondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 20),
                    PillButton(
                      text: 'Đăng ký',
                      onPressed: _register,
                      backgroundColor: AppColors.white,
                      textColor: AppColors.primary,
                      width: double.infinity,
                      isLoading: auth.isLoading,
                    ),
                    const SizedBox(height: 20),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Already have an account? Login',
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
