import 'dart:async';
import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import 'admin_utils.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  bool _loading = true;
  List<dynamic> _users = [];
  int _page = 1;
  int _totalPages = 1;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load({int? page}) async {
    if (page != null) _page = page;
    setState(() => _loading = true);
    try {
      final params = {
        'page': '$_page',
        'limit': '20',
        if (_searchCtrl.text.trim().isNotEmpty)
          'search': _searchCtrl.text.trim(),
      };
      final res =
          await ApiService.get(ApiConstants.adminUsers, queryParams: params);
      final data = asMap(res['data']);
      final pagination = asMap(data['pagination']);
      if (!mounted) return;
      setState(() {
        _users = asList(data['users']);
        _total = intValue(pagination['total']);
        _totalPages = intValue(pagination['totalPages'], 1);
      });
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _page = 1;
      _load();
    });
    setState(() {});
  }

  Future<void> _changeRole(JsonMap user, String role) async {
    try {
      await ApiService.patch(ApiConstants.adminUserRole(user['id'].toString()),
          body: {'role': role});
      if (mounted) showAdminSnack(context, 'Đã cập nhật vai trò');
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    }
  }

  Future<void> _toggleStatus(JsonMap user) async {
    final isActive = user['isActive'] == true;
    final ok = await confirmAction(
      context,
      title: isActive ? 'Khoá tài khoản?' : 'Mở khoá tài khoản?',
      message: '${isActive ? "Khoá" : "Mở khoá"} tài khoản ${userEmail(user)}?',
      confirmText: isActive ? 'Khoá' : 'Mở khoá',
    );
    if (!ok) return;
    try {
      await ApiService.patch(
          ApiConstants.adminUserStatus(user['id'].toString()),
          body: {'isActive': !isActive});
      if (mounted) {
        showAdminSnack(
            context, isActive ? 'Đã khoá tài khoản' : 'Đã mở khoá tài khoản');
      }
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AdminSearchField(
            controller: _searchCtrl,
            hintText: 'Tìm theo tên, email...',
            onChanged: _onSearch),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              BoldItalicText('Người dùng ($_total)', fontSize: 17),
              const Spacer(),
              if (_totalPages > 1)
                Text('Trang $_page/$_totalPages',
                    style: const TextStyle(color: AppColors.textLight)),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _users.isEmpty
                  ? const AdminEmptyState(message: 'Không tìm thấy người dùng')
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 90),
                        itemCount: _users.length,
                        itemBuilder: (context, index) => _UserCard(
                          user: asMap(_users[index]),
                          onChangeRole: _changeRole,
                          onToggleStatus: _toggleStatus,
                        ),
                      ),
                    ),
        ),
        if (_totalPages > 1)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          _page <= 1 ? null : () => _load(page: _page - 1),
                      icon: const Icon(Icons.chevron_left),
                      label: const Text('Trước'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _page >= _totalPages
                          ? null
                          : () => _load(page: _page + 1),
                      icon: const Icon(Icons.chevron_right),
                      label: const Text('Sau'),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _UserCard extends StatelessWidget {
  final JsonMap user;
  final Future<void> Function(JsonMap user, String role) onChangeRole;
  final Future<void> Function(JsonMap user) onToggleStatus;

  const _UserCard({
    required this.user,
    required this.onChangeRole,
    required this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    final role = user['role']?.toString() ?? 'CUSTOMER';
    final isActive = user['isActive'] == true;
    final canLock = role != 'ADMIN';

    return BorderedCard(
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primary,
                child: Text(
                    userName(user).isNotEmpty
                        ? userName(user)[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                        color: AppColors.white, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BoldItalicText(userName(user), fontSize: 15, maxLines: 1),
                    Text(userEmail(user),
                        style: const TextStyle(
                            color: AppColors.textLight, fontSize: 12)),
                  ],
                ),
              ),
              StatusBadge(
                text: isActive ? 'Hoạt động' : 'Bị khoá',
                color: isActive ? AppColors.success : AppColors.accent,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: role,
                  decoration: const InputDecoration(labelText: 'Vai trò'),
                  items: const [
                    DropdownMenuItem(value: 'CUSTOMER', child: Text('Khách')),
                    DropdownMenuItem(
                        value: 'CANTEEN_STAFF', child: Text('Nhân viên')),
                    DropdownMenuItem(value: 'ADMIN', child: Text('Admin')),
                  ],
                  onChanged: (v) {
                    if (v != null && v != role) onChangeRole(user, v);
                  },
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: canLock ? () => onToggleStatus(user) : null,
                  icon: Icon(
                      isActive ? Icons.lock_outline : Icons.lock_open_outlined,
                      size: 18),
                  label: Text(isActive ? 'Khoá' : 'Mở'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isActive ? AppColors.accent : AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
