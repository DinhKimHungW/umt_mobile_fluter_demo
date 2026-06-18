import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../config/theme.dart';
import '../../../providers/staff_provider.dart';

class StaffMenuScreen extends StatefulWidget {
  const StaffMenuScreen({super.key});

  @override
  State<StaffMenuScreen> createState() => _StaffMenuScreenState();
}

class _StaffMenuScreenState extends State<StaffMenuScreen> {
  final _priceFmt = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StaffProvider>().loadMenu();
    });
  }

  /// Tính nhãn ngày từ ISO date string (vì MenuDay không có trường dayOfWeek)
  String _dayLabel(String dateStr) {
    final d = DateTime.tryParse(dateStr);
    if (d == null) return dateStr;
    const days = ['', 'Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7', 'Chủ nhật'];
    return '${days[d.weekday]} ${d.day}/${d.month}/${d.year}';
  }

  Future<void> _toggleSoldOut(String menuDayDishId, bool currentValue) async {
    final staff = context.read<StaffProvider>();
    final ok = await staff.toggleSoldOut(menuDayDishId, !currentValue);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok
            ? (!currentValue ? 'Đã đánh dấu hết món' : 'Đã mở lại món')
            : (staff.menuError ?? 'Lỗi cập nhật')),
        backgroundColor: ok ? AppColors.success : AppColors.accent,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Thực đơn tuần này'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<StaffProvider>().loadMenu(),
          ),
        ],
      ),
      body: Consumer<StaffProvider>(builder: (_, staff, __) {
        if (staff.menuLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (staff.menuError != null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: AppColors.accent),
                const SizedBox(height: 12),
                Text(staff.menuError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.accent)),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => staff.loadMenu(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử lại'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                  ),
                ),
              ],
            ),
          );
        }
        if (staff.menuDays.isEmpty) {
          return const Center(
            child: Text(
              'Chưa có thực đơn tuần này',
              style: TextStyle(color: AppColors.textLight),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () => staff.loadMenu(),
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: staff.menuDays.length,
            itemBuilder: (_, i) => _buildDayCard(staff.menuDays[i]),
          ),
        );
      }),
    );
  }

  Widget _buildDayCard(Map<String, dynamic> day) {
    final dateStr = day['date']?.toString() ?? '';
    final dishes = (day['dishes'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final soldOutCount = dishes.where((d) => d['isSoldOut'] == true).length;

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
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _dayLabel(dateStr),
                    style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14),
                  ),
                ),
                if (soldOutCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.85),
                      borderRadius: const BorderRadius.all(Radius.circular(10)),
                    ),
                    child: Text(
                      '$soldOutCount hết',
                      style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
          // Dishes
          if (dishes.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Chưa có món',
                  style: TextStyle(color: AppColors.textLight)),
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
    final price = (dish['price'] ?? 0) as num;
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
          decoration:
              isSoldOut ? TextDecoration.lineThrough : TextDecoration.none,
          color: isSoldOut ? AppColors.textLight : AppColors.black,
        ),
      ),
      subtitle: Text(
        _priceFmt.format(price),
        style: TextStyle(
            fontSize: 13,
            color: isSoldOut ? AppColors.textLight : AppColors.primary),
      ),
      trailing: Switch(
        value: !isSoldOut,
        activeThumbColor: AppColors.success,
        activeTrackColor: AppColors.success.withValues(alpha: 0.4),
        inactiveThumbColor: AppColors.accent,
        inactiveTrackColor: AppColors.accent.withValues(alpha: 0.3),
        onChanged: mddId.isEmpty ? null : (_) => _toggleSoldOut(mddId, isSoldOut),
      ),
    );
  }
}

