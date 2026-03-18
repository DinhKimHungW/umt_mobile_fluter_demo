import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/constants.dart';
import '../../../config/theme.dart';
import '../../../providers/staff_provider.dart';
import '../../../services/api_service.dart';

class StaffMenuScreen extends StatefulWidget {
  const StaffMenuScreen({super.key});

  @override
  State<StaffMenuScreen> createState() => _StaffMenuScreenState();
}

class _StaffMenuScreenState extends State<StaffMenuScreen> {
  List<Map<String, dynamic>> _menuDays = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  Future<void> _loadMenu() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await ApiService.get(ApiConstants.canteenMenu);
      final data = res['data'];
      if (data is Map<String, dynamic> && data['days'] is List) {
        _menuDays = (data['days'] as List).cast<Map<String, dynamic>>();
      } else if (data is List) {
        _menuDays = data.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      _error = e.toString();
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _toggleSoldOut(String menuDayDishId, bool currentValue) async {
    final staff = context.read<StaffProvider>();
    final ok = await staff.toggleSoldOut(menuDayDishId, !currentValue);
    if (mounted) {
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(!currentValue ? 'Đã đánh dấu hết món' : 'Đã mở lại món'),
          backgroundColor: AppColors.success,
        ));
        _loadMenu();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(staff.error ?? 'Lỗi'),
          backgroundColor: AppColors.accent,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Thực đơn hôm nay'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadMenu),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!, style: const TextStyle(color: AppColors.accent)))
              : _menuDays.isEmpty
                  ? const Center(child: Text('Chưa có thực đơn', style: TextStyle(color: AppColors.textLight)))
                  : RefreshIndicator(
                      onRefresh: _loadMenu,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _menuDays.length,
                        itemBuilder: (_, i) => _buildDayCard(_menuDays[i]),
                      ),
                    ),
    );
  }

  Widget _buildDayCard(Map<String, dynamic> day) {
    final date = day['date']?.toString() ?? '';
    final dayLabel = day['dayOfWeek']?.toString() ?? '';
    final dishes = (day['dishes'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Day header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Text(
              '$dayLabel - $date',
              style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          // Dishes
          if (dishes.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Chưa có món', style: TextStyle(color: AppColors.textLight)),
            )
          else
            ...dishes.map((d) => _buildDishTile(d)),
        ],
      ),
    );
  }

  Widget _buildDishTile(Map<String, dynamic> menuDayDish) {
    final dish = menuDayDish['dish'] as Map<String, dynamic>? ?? {};
    final name = dish['name'] ?? 'Món ăn';
    final price = dish['price'] ?? 0;
    final isSoldOut = menuDayDish['isSoldOut'] == true;
    final mddId = menuDayDish['id']?.toString() ?? '';

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isSoldOut
            ? AppColors.accent.withValues(alpha: 0.15)
            : AppColors.success.withValues(alpha: 0.15),
        child: Icon(
          isSoldOut ? Icons.block : Icons.restaurant,
          color: isSoldOut ? AppColors.accent : AppColors.success,
          size: 20,
        ),
      ),
      title: Text(
        name,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          decoration: isSoldOut ? TextDecoration.lineThrough : TextDecoration.none,
          color: isSoldOut ? AppColors.textLight : AppColors.black,
        ),
      ),
      subtitle: Text('${price}đ', style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
      trailing: Switch(
        value: !isSoldOut,
        activeTrackColor: AppColors.success,
        onChanged: (_) => _toggleSoldOut(mddId, isSoldOut),
      ),
    );
  }
}
