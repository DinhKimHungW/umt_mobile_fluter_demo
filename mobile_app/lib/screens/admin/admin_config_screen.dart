import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import 'admin_utils.dart';

class AdminConfigScreen extends StatefulWidget {
  const AdminConfigScreen({super.key});

  @override
  State<AdminConfigScreen> createState() => _AdminConfigScreenState();
}

class _AdminConfigScreenState extends State<AdminConfigScreen> {
  bool _loading = true;
  List<dynamic> _configs = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get(ApiConstants.adminConfig);
      if (mounted) setState(() => _configs = asList(res['data']));
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _edit(JsonMap item) async {
    final key = item['key']?.toString() ?? '';
    final ctrl = TextEditingController(text: item['value']?.toString() ?? '');
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BoldItalicText('Cập nhật cấu hình', fontSize: 20),
            const SizedBox(height: 8),
            Text(key, style: const TextStyle(color: AppColors.textLight)),
            const SizedBox(height: 16),
            TextField(
                controller: ctrl,
                decoration: const InputDecoration(labelText: 'Giá trị')),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                    child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Huỷ'))),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      if (ctrl.text.trim().isEmpty) {
                        showAdminSnack(ctx, 'Giá trị không được trống',
                            success: false);
                        return;
                      }
                      try {
                        await ApiService.patch(ApiConstants.adminConfigKey(key),
                            body: {'value': ctrl.text.trim()});
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } catch (e) {
                        if (ctx.mounted) {
                          showAdminSnack(ctx, e.toString(), success: false);
                        }
                      }
                    },
                    child: const Text('Lưu'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
    if (saved == true) {
      if (mounted) showAdminSnack(context, 'Đã cập nhật cấu hình');
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_configs.isEmpty) {
      return const AdminEmptyState(message: 'Chưa có cấu hình hệ thống');
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        itemCount: _configs.length,
        itemBuilder: (context, index) {
          final item = asMap(_configs[index]);
          return BorderedCard(
            margin: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: const Icon(Icons.settings_outlined,
                      color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BoldItalicText(item['key']?.toString() ?? 'config',
                          fontSize: 15),
                      const SizedBox(height: 4),
                      Text(item['value']?.toString() ?? '',
                          style: const TextStyle(color: AppColors.textLight),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined,
                      color: AppColors.secondary),
                  onPressed: () => _edit(item),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
