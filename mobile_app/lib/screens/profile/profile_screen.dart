import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _studentIdCtrl = TextEditingController();
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _nameCtrl.text = user.profile?.fullName ?? '';
      _phoneCtrl.text = user.profile?.phoneNumber ?? '';
      _studentIdCtrl.text = user.profile?.studentId ?? '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _studentIdCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const BoldItalicText('Tài khoản', fontSize: 20, color: AppColors.white),
        actions: [
          if (!_editing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => _editing = true),
            ),
        ],
      ),
      body: user == null
          ? const Center(child: Text('Chưa đăng nhập'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Avatar & name
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 45,
                        backgroundColor: AppColors.primary,
                        backgroundImage: user.profile?.avatarUrl != null
                            ? NetworkImage(user.profile!.avatarUrl!)
                            : null,
                        child: user.profile?.avatarUrl == null
                            ? Text(
                                (user.profile?.fullName ?? user.email).isNotEmpty ? (user.profile?.fullName ?? user.email)[0].toUpperCase() : '?',
                                style: const TextStyle(color: AppColors.white, fontSize: 32, fontWeight: FontWeight.bold),
                              )
                            : null,
                      ),
                      const SizedBox(height: 12),
                      BoldItalicText(user.profile?.fullName ?? user.email, fontSize: 20),
                      const SizedBox(height: 4),
                      Text(user.email, style: const TextStyle(color: AppColors.textLight)),
                      const SizedBox(height: 4),
                      StatusBadge(
                        text: user.role == 'ADMIN' ? 'Admin' : user.role == 'CANTEEN_STAFF' ? 'Nhân viên' : 'Sinh viên',
                        color: AppColors.secondary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                if (_editing) ...[
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Họ và tên',
                            prefixIcon: Icon(Icons.person),
                          ),
                          validator: (v) => v == null || v.isEmpty ? 'Không được trống' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _phoneCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Số điện thoại',
                            prefixIcon: Icon(Icons.phone),
                          ),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _studentIdCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Mã sinh viên',
                            prefixIcon: Icon(Icons.school),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: PillButton(
                                text: 'Huỷ',
                                backgroundColor: AppColors.textLight,
                                onPressed: () => setState(() => _editing = false),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: PillButton(
                                text: 'Cập nhật',
                                onPressed: () => _saveProfile(),
                                isLoading: auth.isLoading,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  _infoTile(Icons.phone, 'Số điện thoại', user.profile?.phoneNumber ?? 'Chưa cập nhật'),
                  _infoTile(Icons.school, 'Mã sinh viên', user.profile?.studentId ?? 'Chưa cập nhật'),
                  const SizedBox(height: 24),
                  PillButton(
                    text: 'Đăng xuất',
                    backgroundColor: AppColors.accent,
                    width: double.infinity,
                    onPressed: () {
                      auth.logout();
                      Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
                    },
                  ),
                ],
              ],
            ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
      subtitle: BoldItalicText(value, fontSize: 14),
      contentPadding: EdgeInsets.zero,
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await context.read<AuthProvider>().updateProfile(
          fullName: _nameCtrl.text.trim(),
          studentId: _studentIdCtrl.text.trim(),
          phoneNumber: _phoneCtrl.text.trim(),
        );
    if (mounted) {
      if (ok) {
        setState(() => _editing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật thành công'), backgroundColor: AppColors.success),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật thất bại'), backgroundColor: AppColors.accent),
        );
      }
    }
  }
}
