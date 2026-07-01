import 'dart:convert';
import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import 'admin_utils.dart';

class AdminMenuScreen extends StatefulWidget {
  const AdminMenuScreen({super.key});

  @override
  State<AdminMenuScreen> createState() => _AdminMenuScreenState();
}

class _AdminMenuScreenState extends State<AdminMenuScreen> {
  bool _loading = true;
  bool _saving = false;
  DateTime _weekStart = weekMonday(DateTime.now());
  final Map<String, List<String>> _weekMenu = {};
  String _original = '{}';
  List<JsonMap> _dishes = [];

  List<DateTime> get _days =>
      List.generate(7, (i) => _weekStart.add(Duration(days: i)));
  DateTime get _weekEnd => _weekStart.add(const Duration(days: 6));
  bool get _hasChanges => jsonEncode(_weekMenu) != _original;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiService.get(ApiConstants.adminMenu, queryParams: {
          'startDate': apiDate(_weekStart),
          'endDate': apiDate(_weekEnd),
        }),
        ApiService.get(ApiConstants.adminDishes),
      ]);

      final menu = <String, List<String>>{};
      for (final raw in asList(results[0]['data'])) {
        final item = asMap(raw);
        final date = DateTime.tryParse(item['date']?.toString() ?? '');
        if (date == null) continue;
        final key = apiDate(date);
        menu[key] = asList(item['dishes'])
            .map((d) {
              final m = asMap(d);
              return (m['dishId'] ?? asMap(m['dish'])['id']).toString();
            })
            .where((id) => id.isNotEmpty)
            .toList();
      }

      if (!mounted) return;
      setState(() {
        _weekMenu
          ..clear()
          ..addAll(menu);
        _original = jsonEncode(_weekMenu);
        _dishes = asList(results[1]['data']).map(asMap).toList();
      });
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  JsonMap? _dishById(String id) {
    return _dishes.where((d) => d['id']?.toString() == id).firstOrNull;
  }

  Future<void> _saveWeek() async {
    setState(() => _saving = true);
    try {
      final weekData = _days.map((day) {
        final key = apiDate(day);
        return {'date': key, 'dishIds': _weekMenu[key] ?? <String>[]};
      }).toList();
      await ApiService.post(ApiConstants.adminMenuWeek,
          body: {'weekData': weekData});
      if (mounted) showAdminSnack(context, 'Đã lưu thực đơn tuần');
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _toggleDish(String dateKey, String dishId) {
    final current = List<String>.from(_weekMenu[dateKey] ?? const []);
    if (current.contains(dishId)) {
      current.remove(dishId);
    } else {
      current.add(dishId);
    }
    setState(() => _weekMenu[dateKey] = current);
  }

  void _removeDish(String dateKey, String dishId) {
    final current = List<String>.from(_weekMenu[dateKey] ?? const []);
    current.remove(dishId);
    setState(() => _weekMenu[dateKey] = current);
  }

  void _changeWeek(int delta) {
    setState(() => _weekStart = _weekStart.add(Duration(days: 7 * delta)));
    _load();
  }

  Future<void> _openDishPicker(String dateKey, String label) async {
    final searchCtrl = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final q = searchCtrl.text.trim().toLowerCase();
          final dishes = _dishes.where((dish) {
            if (dish['isActive'] == false) return false;
            if (q.isEmpty) return true;
            return (dish['name']?.toString().toLowerCase() ?? '').contains(q);
          }).toList();

          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.78,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BoldItalicText('Chọn món - $label', fontSize: 20),
                  const SizedBox(height: 14),
                  TextField(
                    controller: searchCtrl,
                    decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search), hintText: 'Tìm món...'),
                    onChanged: (_) => setSheetState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: dishes.isEmpty
                        ? const AdminEmptyState(message: 'Không tìm thấy món')
                        : ListView.builder(
                            itemCount: dishes.length,
                            itemBuilder: (context, index) {
                              final dish = dishes[index];
                              final id = dish['id'].toString();
                              final checked =
                                  (_weekMenu[dateKey] ?? const []).contains(id);
                              return CheckboxListTile(
                                value: checked,
                                onChanged: (_) {
                                  _toggleDish(dateKey, id);
                                  setSheetState(() {});
                                },
                                secondary: ProductImage(
                                    imageUrl: dish['imageUrl']?.toString(),
                                    width: 44,
                                    height: 44),
                                title: Text(
                                    dish['name']?.toString() ?? 'Món ăn',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                                subtitle: Text(money(dish['price'])),
                                activeColor: AppColors.secondary,
                              );
                            },
                          ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Xong'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    searchCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: !_hasChanges || _saving ? null : _saveWeek,
            icon: const Icon(Icons.save_outlined),
            label: Text(_saving
                ? 'Đang lưu...'
                : _hasChanges
                    ? 'Lưu thực đơn tuần'
                    : 'Đã lưu'),
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                IconButton(
                    onPressed: () => _changeWeek(-1),
                    icon: const Icon(Icons.chevron_left)),
                Expanded(
                  child: Column(
                    children: [
                      BoldItalicText(
                          '${displayDate(_weekStart)} - ${displayDate(_weekEnd)}',
                          fontSize: 15,
                          textAlign: TextAlign.center),
                      if (_hasChanges)
                        const Text('Có thay đổi chưa lưu',
                            style: TextStyle(
                                color: Colors.orange,
                                fontSize: 12,
                                fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                IconButton(
                    onPressed: () => _changeWeek(1),
                    icon: const Icon(Icons.chevron_right)),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      itemCount: _days.length,
                      itemBuilder: (context, index) {
                        final day = _days[index];
                        final key = apiDate(day);
                        final dishIds = _weekMenu[key] ?? const [];
                        final today = apiDate(day) == apiDate(DateTime.now());
                        final label = [
                          'Thứ 2',
                          'Thứ 3',
                          'Thứ 4',
                          'Thứ 5',
                          'Thứ 6',
                          'Thứ 7',
                          'CN'
                        ][index];
                        return BorderedCard(
                          margin: const EdgeInsets.only(bottom: 12),
                          borderWidth: today ? 3 : 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  StatusBadge(
                                      text: label,
                                      color: today
                                          ? AppColors.secondary
                                          : AppColors.primary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                      child: BoldItalicText(displayDate(day),
                                          fontSize: 15)),
                                  TextButton.icon(
                                    onPressed: () =>
                                        _openDishPicker(key, label),
                                    icon: const Icon(Icons.add),
                                    label: const Text('Món'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              if (dishIds.isEmpty)
                                const Text('Chưa có món',
                                    style:
                                        TextStyle(color: AppColors.textLight))
                              else
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: dishIds.map((dishId) {
                                    final dish = _dishById(dishId);
                                    if (dish == null) {
                                      return const SizedBox.shrink();
                                    }
                                    return Chip(
                                      avatar: const Icon(Icons.restaurant,
                                          size: 16),
                                      label: Text(
                                          dish['name']?.toString() ?? 'Món'),
                                      onDeleted: () => _removeDish(key, dishId),
                                      deleteIconColor: AppColors.accent,
                                      backgroundColor: AppColors.secondary
                                          .withValues(alpha: 0.1),
                                    );
                                  }).toList(),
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
