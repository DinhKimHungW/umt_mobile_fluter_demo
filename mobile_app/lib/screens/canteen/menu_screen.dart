import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/canteen.dart';
import '../../config/constants.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import 'canteen_order_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  List<MenuDay> _menuDays = [];
  bool _loading = true;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  Future<void> _loadMenu() async {
    setState(() => _loading = true);
    try {
      final startOfWeek = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
      final endOfWeek = startOfWeek.add(const Duration(days: 6));
      final fmt = DateFormat('yyyy-MM-dd');
      final res = await ApiService.get('${ApiConstants.canteenMenu}?startDate=${fmt.format(startOfWeek)}&endDate=${fmt.format(endOfWeek)}');
      final list = (res['data'] as List?) ?? [];
      _menuDays = list.map((e) => MenuDay.fromJson(e)).toList();
    } catch (_) {}
    setState(() => _loading = false);
  }

  MenuDay? get _todayMenu {
    final fmt = DateFormat('yyyy-MM-dd');
    final target = fmt.format(_selectedDate);
    try {
      return _menuDays.firstWhere((m) => fmt.format(m.date) == target);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final daysOfWeek = List.generate(7, (i) {
      final startOfWeek = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
      return startOfWeek.add(Duration(days: i));
    });

    return Scaffold(
      appBar: AppBar(
        title: const BoldItalicText('Thực đơn căn tin', fontSize: 20, color: AppColors.white),
      ),
      body: Column(
        children: [
          // Date selector
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            color: AppColors.primary.withValues(alpha: 0.05),
            child: SizedBox(
              height: 72,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: daysOfWeek.length,
                itemBuilder: (context, i) {
                  final day = daysOfWeek[i];
                  final isSelected = DateFormat('yyyy-MM-dd').format(day) ==
                      DateFormat('yyyy-MM-dd').format(_selectedDate);
                  final dayName = DateFormat.E('vi').format(day);
                  return GestureDetector(
                    onTap: () => setState(() => _selectedDate = day),
                    child: Container(
                      width: 52,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(dayName,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: isSelected ? AppColors.white : AppColors.textLight,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('${day.day}',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  fontStyle: FontStyle.italic,
                                  color: isSelected ? AppColors.white : AppColors.primary)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          // Menu content
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _todayMenu == null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.restaurant_menu, size: 64, color: AppColors.textLight),
                            const SizedBox(height: 12),
                            Text('Không có thực đơn ngày ${DateFormat('dd/MM').format(_selectedDate)}',
                                style: const TextStyle(color: AppColors.textLight)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadMenu,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _todayMenu!.dishes.length,
                          itemBuilder: (context, index) {
                            final menuDish = _todayMenu!.dishes[index];
                            final dish = menuDish.dish;
                            if (dish == null) return const SizedBox.shrink();
                            final isUnavailable = menuDish.isSoldOut || !dish.isActive;
                            return Opacity(
                              opacity: isUnavailable ? 0.6 : 1.0,
                              child: BorderedCard(
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: dish.imageUrl != null && dish.imageUrl!.isNotEmpty
                                        ? Image.network(
                                            ApiConstants.imageProxy(dish.imageUrl!.split(',').first.trim()),
                                            width: 90,
                                            height: 90,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => Container(
                                              width: 90,
                                              height: 90,
                                              color: AppColors.background,
                                              child: const Icon(Icons.restaurant, color: AppColors.textLight),
                                            ),
                                          )
                                        : Container(
                                            width: 90,
                                            height: 90,
                                            color: AppColors.background,
                                            child: const Icon(Icons.restaurant, color: AppColors.textLight),
                                          ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        BoldItalicText(dish.name, fontSize: 15),
                                        if (dish.description != null) ...[
                                          const SizedBox(height: 4),
                                          Text(dish.description!,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
                                        ],
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            BoldItalicText(
                                              NumberFormat.currency(locale: 'vi_VN', symbol: 'đ').format(dish.price),
                                              fontSize: 14,
                                              color: AppColors.accent,
                                            ),
                                            const Spacer(),
                                            if (!dish.isActive)
                                              const StatusBadge(text: 'Ngừng phục vụ', color: Colors.grey)
                                            else if (menuDish.isSoldOut)
                                              const StatusBadge(text: 'Hết món', color: AppColors.accent),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: _todayMenu != null
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CanteenOrderScreen(menuDay: _todayMenu!),
                  ),
                );
              },
              icon: const Icon(Icons.shopping_basket),
              label: const BoldItalicText('Đặt món', fontSize: 14, color: AppColors.white),
              backgroundColor: AppColors.primary,
            )
          : null,
    );
  }
}
