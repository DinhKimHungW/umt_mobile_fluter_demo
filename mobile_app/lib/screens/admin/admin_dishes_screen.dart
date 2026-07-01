import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import 'admin_utils.dart';

class AdminDishesScreen extends StatefulWidget {
  const AdminDishesScreen({super.key});

  @override
  State<AdminDishesScreen> createState() => _AdminDishesScreenState();
}

class _AdminDishesScreenState extends State<AdminDishesScreen> {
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
      final res = await ApiService.get(ApiConstants.adminDishes);
      if (mounted) setState(() => _items = asList(res['data']));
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
    final isEdit = item != null;
    final nameCtrl =
        TextEditingController(text: item?['name']?.toString() ?? '');
    final priceCtrl =
        TextEditingController(text: item?['price']?.toString() ?? '');
    final imageCtrl =
        TextEditingController(text: item?['imageUrl']?.toString() ?? '');
    final descCtrl =
        TextEditingController(text: item?['description']?.toString() ?? '');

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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BoldItalicText(isEdit ? 'Cập nhật món ăn' : 'Thêm món ăn',
                  fontSize: 20),
              const SizedBox(height: 16),
              TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Tên món')),
              const SizedBox(height: 12),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Giá'),
              ),
              const SizedBox(height: 12),
              TextField(
                  controller: imageCtrl,
                  decoration: const InputDecoration(labelText: 'URL ảnh')),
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
                        final body = {
                          'name': nameCtrl.text.trim(),
                          'price': doubleValue(priceCtrl.text),
                          if (imageCtrl.text.trim().isNotEmpty)
                            'imageUrl': imageCtrl.text.trim(),
                          'description': descCtrl.text.trim(),
                        };
                        if (body['name'].toString().isEmpty ||
                            doubleValue(body['price']) < 0) {
                          showAdminSnack(ctx, 'Vui lòng nhập tên và giá hợp lệ',
                              success: false);
                          return;
                        }
                        try {
                          if (isEdit) {
                            await ApiService.put(
                                ApiConstants.adminDish(item['id'].toString()),
                                body: body);
                          } else {
                            await ApiService.post(ApiConstants.adminDishes,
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
    );

    nameCtrl.dispose();
    priceCtrl.dispose();
    imageCtrl.dispose();
    descCtrl.dispose();

    if (saved == true) {
      if (mounted) {
        showAdminSnack(
            context, isEdit ? 'Đã cập nhật món ăn' : 'Đã tạo món ăn');
      }
      await _load();
    }
  }

  Future<void> _toggleActive(JsonMap item) async {
    try {
      await ApiService.put(
        ApiConstants.adminDish(item['id'].toString()),
        body: {'isActive': item['isActive'] != true},
      );
      if (mounted) {
        showAdminSnack(context,
            item['isActive'] == true ? 'Đã tạm ngưng món' : 'Đã mở bán lại');
      }
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    }
  }

  Future<void> _delete(JsonMap item) async {
    final ok = await confirmAction(
      context,
      title: 'Xoá món ăn?',
      message: 'Xoá món "${item['name']}"?',
      confirmText: 'Xoá',
    );
    if (!ok) return;
    try {
      await ApiService.delete(ApiConstants.adminDish(item['id'].toString()));
      if (mounted) showAdminSnack(context, 'Đã xoá món ăn');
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
              hintText: 'Tìm món ăn...',
              onChanged: (_) => setState(() {})),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const AdminEmptyState(message: 'Không có món ăn')
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            final active = item['isActive'] != false;
                            return BorderedCard(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ProductImage(
                                      imageUrl: item['imageUrl']?.toString(),
                                      width: 68,
                                      height: 68),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        BoldItalicText(
                                            item['name']?.toString() ??
                                                'Món ăn',
                                            fontSize: 15,
                                            maxLines: 2),
                                        const SizedBox(height: 4),
                                        BoldItalicText(money(item['price']),
                                            fontSize: 14,
                                            color: AppColors.accent),
                                        const SizedBox(height: 6),
                                        StatusBadge(
                                          text:
                                              active ? 'Còn món' : 'Tạm ngưng',
                                          color: active
                                              ? AppColors.success
                                              : AppColors.accent,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    children: [
                                      Switch(
                                        value: active,
                                        onChanged: (_) => _toggleActive(item),
                                        activeThumbColor: AppColors.success,
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(
                                                Icons.edit_outlined,
                                                color: AppColors.secondary),
                                            onPressed: () => _openForm(item),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                                Icons.delete_outline,
                                                color: AppColors.accent),
                                            onPressed: () => _delete(item),
                                          ),
                                        ],
                                      ),
                                    ],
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
