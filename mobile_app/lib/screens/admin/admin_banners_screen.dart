import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import 'admin_utils.dart';

class AdminBannersScreen extends StatefulWidget {
  const AdminBannersScreen({super.key});

  @override
  State<AdminBannersScreen> createState() => _AdminBannersScreenState();
}

class _AdminBannersScreenState extends State<AdminBannersScreen> {
  bool _loading = true;
  List<dynamic> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get(ApiConstants.adminBanners);
      if (mounted) setState(() => _items = asList(res['data']));
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([JsonMap? item]) async {
    final isEdit = item != null;
    final titleCtrl =
        TextEditingController(text: item?['title']?.toString() ?? '');
    final imageCtrl =
        TextEditingController(text: item?['imageUrl']?.toString() ?? '');
    final linkCtrl =
        TextEditingController(text: item?['link']?.toString() ?? '');
    bool isActive = item?['isActive'] != false;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BoldItalicText(isEdit ? 'Sửa banner' : 'Thêm banner',
                    fontSize: 20),
                const SizedBox(height: 16),
                TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Tiêu đề')),
                const SizedBox(height: 12),
                TextField(
                    controller: imageCtrl,
                    decoration: const InputDecoration(labelText: 'URL ảnh')),
                const SizedBox(height: 12),
                TextField(
                    controller: linkCtrl,
                    decoration:
                        const InputDecoration(labelText: 'URL liên kết')),
                SwitchListTile(
                  value: isActive,
                  onChanged: (v) => setSheetState(() => isActive = v),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Hiển thị banner'),
                  activeThumbColor: AppColors.success,
                ),
                const SizedBox(height: 12),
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
                          if (titleCtrl.text.trim().isEmpty ||
                              imageCtrl.text.trim().isEmpty) {
                            showAdminSnack(
                                ctx, 'Vui lòng nhập tiêu đề và URL ảnh',
                                success: false);
                            return;
                          }
                          final body = {
                            'title': titleCtrl.text.trim(),
                            'imageUrl': imageCtrl.text.trim(),
                            if (linkCtrl.text.trim().isNotEmpty)
                              'link': linkCtrl.text.trim(),
                            'isActive': isActive,
                          };
                          try {
                            if (isEdit) {
                              await ApiService.put(
                                  ApiConstants.adminBanner(
                                      item['id'].toString()),
                                  body: body);
                            } else {
                              await ApiService.post(ApiConstants.adminBanners,
                                  body: body);
                            }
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
        ),
      ),
    );

    titleCtrl.dispose();
    imageCtrl.dispose();
    linkCtrl.dispose();

    if (saved == true) {
      if (mounted) {
        showAdminSnack(
            context, isEdit ? 'Đã cập nhật banner' : 'Đã tạo banner');
      }
      await _load();
    }
  }

  Future<void> _delete(JsonMap item) async {
    final ok = await confirmAction(
      context,
      title: 'Xoá banner?',
      message: 'Xoá banner "${item['title']}"?',
      confirmText: 'Xoá',
    );
    if (!ok) return;
    try {
      await ApiService.delete(ApiConstants.adminBanner(item['id'].toString()));
      if (mounted) showAdminSnack(context, 'Đã xoá banner');
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Thêm'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const AdminEmptyState(message: 'Chưa có banner')
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = asMap(_items[index]);
                      final active = item['isActive'] != false;
                      return BorderedCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ProductImage(
                                imageUrl: item['imageUrl']?.toString(),
                                height: 150,
                                width: double.infinity),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                    child: BoldItalicText(
                                        item['title']?.toString() ?? 'Banner',
                                        fontSize: 16)),
                                StatusBadge(
                                  text: active ? 'Đang hiện' : 'Đã ẩn',
                                  color: active
                                      ? AppColors.success
                                      : AppColors.textLight,
                                ),
                              ],
                            ),
                            if (item['link'] != null) ...[
                              const SizedBox(height: 4),
                              Text(item['link'].toString(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: AppColors.textLight,
                                      fontSize: 12)),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () => _openForm(item),
                                  icon: const Icon(Icons.edit_outlined),
                                  label: const Text('Sửa'),
                                ),
                                TextButton.icon(
                                  onPressed: () => _delete(item),
                                  icon: const Icon(Icons.delete_outline,
                                      color: AppColors.accent),
                                  label: const Text('Xoá',
                                      style:
                                          TextStyle(color: AppColors.accent)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
