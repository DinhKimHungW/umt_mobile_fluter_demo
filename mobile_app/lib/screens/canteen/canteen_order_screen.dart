import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/canteen.dart';
import '../../config/constants.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';

class CanteenOrderScreen extends StatefulWidget {
  final MenuDay menuDay;
  const CanteenOrderScreen({super.key, required this.menuDay});

  @override
  State<CanteenOrderScreen> createState() => _CanteenOrderScreenState();
}

class _CanteenOrderScreenState extends State<CanteenOrderScreen> {
  final _fmt = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
  final Map<String, int> _quantities = {};
  List<PickupSlot> _slots = [];
  PickupSlot? _selectedSlot;
  String _paymentMethod = 'BANKING';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadSlots();
  }

  Future<void> _loadSlots() async {
    try {
      final res = await ApiService.get(ApiConstants.canteenSlots);
      final list = (res['data'] as List?) ?? [];
      setState(() {
        _slots = list.map((e) => PickupSlot.fromJson(e)).toList();
      });
    } catch (_) {}
  }

  double get _total {
    double sum = 0;
    for (final md in widget.menuDay.dishes) {
      if (md.dish == null) continue;
      final qty = _quantities[md.dish!.id] ?? 0;
      if (qty > 0) sum += md.dish!.price * qty;
    }
    return sum;
  }

  int get _itemCount => _quantities.values.fold(0, (a, b) => a + b);

  Future<void> _placeOrder() async {
    if (_selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn khung giờ nhận'), backgroundColor: AppColors.accent),
      );
      return;
    }
    if (_itemCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ít nhất 1 món'), backgroundColor: AppColors.accent),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final items = <Map<String, dynamic>>[];
      _quantities.forEach((dishId, qty) {
        if (qty > 0) items.add({'dishId': dishId, 'quantity': qty});
      });
      await ApiService.post(ApiConstants.canteenOrders, body: {
        'pickupSlotId': _selectedSlot!.id,
        'date': DateFormat('yyyy-MM-dd').format(widget.menuDay.date),
        'items': items,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đặt món thành công!'), backgroundColor: AppColors.success),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: AppColors.accent),
        );
      }
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const BoldItalicText('Đặt món căn tin', fontSize: 20, color: AppColors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const BoldItalicText('Chọn món', fontSize: 18),
          const SizedBox(height: 8),
          ...widget.menuDay.dishes.map((md) {
            final dish = md.dish;
            if (dish == null) return const SizedBox.shrink();
            final qty = _quantities[dish.id] ?? 0;
            final isUnavailable = md.isSoldOut || !dish.isActive;
            return Opacity(
              opacity: isUnavailable ? 0.6 : 1.0,
              child: BorderedCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: BoldItalicText(dish.name, fontSize: 14)),
                            if (!dish.isActive)
                              const StatusBadge(text: 'Ngừng phục vụ', color: Colors.grey)
                            else if (md.isSoldOut)
                              const StatusBadge(text: 'Hết', color: AppColors.accent),
                          ],
                        ),
                        const SizedBox(height: 4),
                        BoldItalicText(_fmt.format(dish.price), fontSize: 13, color: AppColors.accent),
                      ],
                    ),
                  ),
                  if (!isUnavailable)
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.primary),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: qty > 0 ? () => setState(() => _quantities[dish.id] = qty - 1) : null,
                            child: const Padding(padding: EdgeInsets.all(6), child: Icon(Icons.remove, size: 16)),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          InkWell(
                            onTap: () => setState(() => _quantities[dish.id] = qty + 1),
                            child: const Padding(padding: EdgeInsets.all(6), child: Icon(Icons.add, size: 16)),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            );
          }),

          const SizedBox(height: 20),
          const BoldItalicText('Khung giờ nhận', fontSize: 18),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _slots.map((slot) {
              final isSelected = _selectedSlot?.id == slot.id;
              return ChoiceChip(
                label: Text('${slot.startTime} - ${slot.endTime}',
                    style: TextStyle(
                      color: isSelected ? AppColors.white : AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                    )),
                selected: isSelected,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.white,
                side: const BorderSide(color: AppColors.primary, width: 2),
                onSelected: (_) => setState(() => _selectedSlot = slot),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          const BoldItalicText('Thanh toán', fontSize: 18),
          const SizedBox(height: 8),
          RadioGroup<String>(
            groupValue: _paymentMethod,
            onChanged: (v) { if (v != null) setState(() => _paymentMethod = v); },
            child: Column(
              children: [
                ('BANKING', 'Chuyển khoản', Icons.account_balance),
                ('E_WALLET', 'Ví điện tử', Icons.account_balance_wallet),
                ('CASH', 'Tiền mặt', Icons.money),
              ].map((e) => RadioListTile<String>(
                    value: e.$1,
                    title: Text(e.$2),
                    secondary: Icon(e.$3, color: AppColors.primary),
                    activeColor: AppColors.primary,
                    dense: true,
                  )).toList(),
            ),
          ),

          const SizedBox(height: 80),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppColors.white,
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, -2))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BoldItalicText('$_itemCount món', fontSize: 16),
                  BoldItalicText(_fmt.format(_total), fontSize: 20, color: AppColors.accent),
                ],
              ),
              const SizedBox(height: 12),
              PillButton(
                text: 'Đặt món',
                onPressed: () => _placeOrder(),
                isLoading: _loading,
                width: double.infinity,
                backgroundColor: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
