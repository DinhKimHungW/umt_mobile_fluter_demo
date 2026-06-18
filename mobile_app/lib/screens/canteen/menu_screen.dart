import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../models/canteen.dart';
import '../../providers/canteen_provider.dart';
import '../../widgets/common_widgets.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final _fmt = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  // Local UI state
  DateTime _selectedDate = DateTime.now();
  final Map<String, int> _quantities = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CanteenProvider>().loadForDate(_selectedDate);
    });
  }

  double get _total {
    double sum = 0;
    final menu = context.read<CanteenProvider>().menuForDate(_selectedDate);
    if (menu == null) return 0;
    for (final md in menu.dishes) {
      if (md.dish == null) continue;
      final qty = _quantities[md.dish!.id] ?? 0;
      if (qty > 0) sum += md.dish!.price * qty;
    }
    return sum;
  }

  int get _itemCount => _quantities.values.fold(0, (a, b) => a + b);

  void _toggleDish(String dishId) {
    setState(() {
      if ((_quantities[dishId] ?? 0) > 0) {
        _quantities.remove(dishId);
      } else {
        _quantities[dishId] = 1;
      }
    });
  }

  void _incrementDish(String dishId) =>
      setState(() => _quantities[dishId] = (_quantities[dishId] ?? 0) + 1);

  void _decrementDish(String dishId) {
    setState(() {
      final current = _quantities[dishId] ?? 0;
      if (current <= 1) {
        _quantities.remove(dishId);
      } else {
        _quantities[dishId] = current - 1;
      }
    });
  }

  void _showCheckout() async {
    final canteen = context.read<CanteenProvider>();
    if (canteen.slots.isEmpty) {
      await canteen.reloadSlots();
      if (!mounted) return;
    }

    final slots = context.read<CanteenProvider>().slots;
    if (slots.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(canteen.error ?? 'Chưa có khung giờ nhận món. Vui lòng thử lại sau.'),
          backgroundColor: AppColors.accent,
        ),
      );
      return;
    }

    final slot = await showModalBottomSheet<PickupSlot>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CheckoutSheet(
        slots: slots,
        total: _total,
        itemCount: _itemCount,
        fmt: _fmt,
      ),
    );
    if (slot != null) await _placeOrder(slot);
  }

  Future<void> _placeOrder(PickupSlot slot) async {
    final canteen = context.read<CanteenProvider>();
    final result = await canteen.placeOrder(
      slot: slot,
      date: _selectedDate,
      quantities: Map.from(_quantities),
    );
    if (!mounted) return;
    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đặt món thành công!'),
          backgroundColor: AppColors.success,
        ),
      );
      setState(() => _quantities.clear());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: ${canteen.error ?? "Không thể đặt món"}'),
          backgroundColor: AppColors.accent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canteen = context.watch<CanteenProvider>();
    final todayMenu = canteen.menuForDate(_selectedDate);

    final daysOfWeek = List.generate(7, (i) {
      final startOfWeek =
          _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
      return startOfWeek.add(Duration(days: i));
    });

    return Scaffold(
      backgroundColor: Colors.transparent,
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
                    onTap: () {
                      setState(() {
                        _selectedDate = day;
                        _quantities.clear();
                      });
                      // Only reload from network if we're switching weeks
                      canteen.loadForDate(day);
                    },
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
            child: canteen.isLoading
                ? const Center(child: CircularProgressIndicator())
                : todayMenu == null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.restaurant_menu, size: 64, color: AppColors.textLight),
                            const SizedBox(height: 12),
                            Text(
                              'Không có thực đơn ngày ${DateFormat('dd/MM').format(_selectedDate)}',
                              style: const TextStyle(color: AppColors.textLight),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: canteen.reloadMenu,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                          itemCount: todayMenu.dishes.length,
                          itemBuilder: (context, index) {
                            final menuDish = todayMenu.dishes[index];
                            final dish = menuDish.dish;
                            if (dish == null) return const SizedBox.shrink();
                            final isUnavailable = menuDish.isSoldOut || !dish.isActive;
                            final qty = _quantities[dish.id] ?? 0;
                            final isSelected = qty > 0;
                            return GestureDetector(
                              onTap: isUnavailable ? null : () => _toggleDish(dish.id),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.success.withValues(alpha: 0.05)
                                      : AppColors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected ? AppColors.success : AppColors.primary,
                                    width: isSelected ? 2.5 : 2,
                                  ),
                                ),
                                child: Opacity(
                                  opacity: isUnavailable ? 0.5 : 1.0,
                                  child: Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: dish.imageUrl != null && dish.imageUrl!.isNotEmpty
                                            ? Image.network(
                                                ApiConstants.imageProxy(dish.imageUrl!.split(',').first.trim()),
                                                width: 80,
                                                height: 80,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => Container(
                                                  width: 80,
                                                  height: 80,
                                                  color: AppColors.background,
                                                  child: const Icon(Icons.restaurant, color: AppColors.textLight),
                                                ),
                                              )
                                            : Container(
                                                width: 80,
                                                height: 80,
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
                                                  _fmt.format(dish.price),
                                                  fontSize: 14,
                                                  color: AppColors.accent,
                                                ),
                                                const Spacer(),
                                                if (!dish.isActive)
                                                  const StatusBadge(text: 'Ngừng phục vụ', color: Colors.grey)
                                                else if (menuDish.isSoldOut)
                                                  const StatusBadge(text: 'Hết món', color: AppColors.accent)
                                                else if (isSelected)
                                                  Container(
                                                    decoration: BoxDecoration(
                                                      color: AppColors.success.withValues(alpha: 0.1),
                                                      border: Border.all(color: AppColors.success),
                                                      borderRadius: BorderRadius.circular(20),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        InkWell(
                                                          onTap: () => _decrementDish(dish.id),
                                                          child: const Padding(
                                                            padding: EdgeInsets.all(4),
                                                            child: Icon(Icons.remove, size: 18, color: AppColors.success),
                                                          ),
                                                        ),
                                                        Padding(
                                                          padding: const EdgeInsets.symmetric(horizontal: 10),
                                                          child: BoldItalicText('$qty', fontSize: 15, color: AppColors.success),
                                                        ),
                                                        InkWell(
                                                          onTap: () => _incrementDish(dish.id),
                                                          child: const Padding(
                                                            padding: EdgeInsets.all(4),
                                                            child: Icon(Icons.add, size: 18, color: AppColors.success),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      // Bottom bar with total + order button
      bottomNavigationBar: _itemCount > 0
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, -2))],
                ),
                child: Row(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BoldItalicText('$_itemCount món', fontSize: 13, color: AppColors.textLight),
                        const SizedBox(height: 2),
                        BoldItalicText(_fmt.format(_total), fontSize: 18, color: AppColors.accent),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: PillButton(
                        text: 'Đặt món',
                        onPressed: _showCheckout,
                        backgroundColor: AppColors.success,
                        isLoading: canteen.isOrdering,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}

/// Bottom sheet for checkout — slot picker + COD payment
class _CheckoutSheet extends StatefulWidget {
  final List<PickupSlot> slots;
  final double total;
  final int itemCount;
  final NumberFormat fmt;

  const _CheckoutSheet({
    required this.slots,
    required this.total,
    required this.itemCount,
    required this.fmt,
  });

  @override
  State<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<_CheckoutSheet> {
  PickupSlot? _selectedSlot;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textLight.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const BoldItalicText('Xác nhận đặt món', fontSize: 20),
          const SizedBox(height: 16),

          // Order summary
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BoldItalicText('${widget.itemCount} món', fontSize: 15),
                BoldItalicText(widget.fmt.format(widget.total), fontSize: 18, color: AppColors.accent),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Slot picker
          const BoldItalicText('Khung giờ nhận', fontSize: 16),
          const SizedBox(height: 8),
          if (widget.slots.isEmpty)
            const Text(
              'Chưa có khung giờ nhận món',
              style: TextStyle(color: AppColors.textLight),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.slots.map((slot) {
                final isSelected = _selectedSlot?.id == slot.id;
                return ChoiceChip(
                  label: Text(
                    '${slot.startTime} - ${slot.endTime}',
                    style: TextStyle(
                      color: isSelected ? AppColors.white : AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.white,
                  side: const BorderSide(color: AppColors.primary, width: 2),
                  onSelected: (_) => setState(() => _selectedSlot = slot),
                );
              }).toList(),
            ),
          const SizedBox(height: 20),

          // Payment — COD only
          const BoldItalicText('Thanh toán', fontSize: 16),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.success, width: 2),
            ),
            child: const Row(
              children: [
                Icon(Icons.money, color: AppColors.success),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BoldItalicText('Tiền mặt khi nhận', fontSize: 14, color: AppColors.success),
                      Text('Thanh toán trực tiếp tại quầy',
                          style: TextStyle(fontSize: 12, color: AppColors.textLight)),
                    ],
                  ),
                ),
                Icon(Icons.check_circle, color: AppColors.success),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Confirm button
          PillButton(
            text: 'Xác nhận đặt món',
            onPressed: () {
              if (_selectedSlot == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Vui lòng chọn khung giờ nhận'),
                    backgroundColor: AppColors.accent,
                  ),
                );
                return;
              }
              Navigator.of(context).pop(_selectedSlot);
            },
            width: double.infinity,
            backgroundColor: AppColors.primary,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
