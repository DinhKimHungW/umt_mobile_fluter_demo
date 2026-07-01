import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import 'admin_utils.dart';

class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  final _searchCtrl = TextEditingController();
  bool _loading = true;
  List<dynamic> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get(ApiConstants.adminCategories);
      if (!mounted) return;
      setState(() => _items = asList(res['data']));
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<JsonMap> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _items.map(asMap).where((item) {
      if (q.isEmpty) return true;
      return (item['name']?.toString().toLowerCase() ?? '').contains(q);
    }).toList();
  }

  Future<void> _openForm([JsonMap? item]) async {
    final nameCtrl =
        TextEditingController(text: item?['name']?.toString() ?? '');
    final descCtrl =
        TextEditingController(text: item?['description']?.toString() ?? '');
    final isEdit = item != null;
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
            BoldItalicText(isEdit ? 'Sửa danh mục' : 'Thêm danh mục',
                fontSize: 20),
            const SizedBox(height: 16),
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Tên danh mục')),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Mô tả'),
            ),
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
                      final name = nameCtrl.text.trim();
                      if (name.isEmpty) {
                        showAdminSnack(ctx, 'Tên danh mục không được trống',
                            success: false);
                        return;
                      }
                      try {
                        final body = {
                          'name': name,
                          'description': descCtrl.text.trim()
                        };
                        if (isEdit) {
                          await ApiService.put(
                              ApiConstants.adminCategory(item['id'].toString()),
                              body: body);
                        } else {
                          await ApiService.post(ApiConstants.adminCategories,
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
    );
    nameCtrl.dispose();
    descCtrl.dispose();
    if (saved == true) {
      if (mounted) {
        showAdminSnack(
            context, isEdit ? 'Đã cập nhật danh mục' : 'Đã tạo danh mục');
      }
      await _load();
    }
  }

  Future<void> _delete(JsonMap item) async {
    final ok = await confirmAction(
      context,
      title: 'Xoá danh mục?',
      message:
          'Xoá danh mục "${item['name']}"? Sản phẩm sẽ được chuyển về danh mục mặc định.',
      confirmText: 'Xoá',
    );
    if (!ok) return;
    try {
      await ApiService.delete(
          ApiConstants.adminCategory(item['id'].toString()));
      if (mounted) showAdminSnack(context, 'Đã xoá danh mục');
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Thêm'),
      ),
      body: Column(
        children: [
          AdminSearchField(
            controller: _searchCtrl,
            hintText: 'Tìm danh mục...',
            onChanged: (_) => setState(() {}),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const AdminEmptyState(message: 'Không có danh mục')
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            final count =
                                intValue(asMap(item['_count'])['products']);
                            final isDefault = item['name'] == 'Chưa phân loại';
                            return BorderedCard(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    backgroundColor: AppColors.secondary
                                        .withValues(alpha: 0.12),
                                    child: const Icon(Icons.category_outlined,
                                        color: AppColors.secondary),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        BoldItalicText(
                                            item['name']?.toString() ??
                                                'Danh mục',
                                            fontSize: 15),
                                        if ((item['description']
                                                ?.toString()
                                                .isNotEmpty ??
                                            false))
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 3),
                                            child: Text(
                                                item['description'].toString(),
                                                style: const TextStyle(
                                                    color: AppColors.textLight,
                                                    fontSize: 12)),
                                          ),
                                        const SizedBox(height: 6),
                                        Text('$count sản phẩm',
                                            style: const TextStyle(
                                                color: AppColors.textLight)),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Sửa',
                                    icon: const Icon(Icons.edit_outlined,
                                        color: AppColors.secondary),
                                    onPressed: () => _openForm(item),
                                  ),
                                  IconButton(
                                    tooltip: 'Xoá',
                                    icon: Icon(Icons.delete_outline,
                                        color: isDefault
                                            ? AppColors.textLight
                                            : AppColors.accent),
                                    onPressed:
                                        isDefault ? null : () => _delete(item),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
