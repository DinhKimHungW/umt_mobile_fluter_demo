import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../config/theme.dart';
import '../../../providers/staff_provider.dart';

class StaffOrdersScreen extends StatefulWidget {
  const StaffOrdersScreen({super.key});

  @override
  State<StaffOrdersScreen> createState() => StaffOrdersScreenState();
}

class StaffOrdersScreenState extends State<StaffOrdersScreen> {
  final _fmt = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
  final _statuses = ['ALL', 'PLACED', 'PREPARING', 'READY', 'COMPLETED', 'CANCELLED'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StaffProvider>().loadOrders();
    });
  }

  void reload() => context.read<StaffProvider>().loadOrders();

  String _statusLabel(String s) {
    switch (s) {
      case 'ALL': return 'Tất cả';
      case 'PLACED': return 'Đã đặt';
      case 'PREPARING': return 'Đang CB';
      case 'READY': return 'Sẵn sàng';
      case 'COMPLETED': return 'Hoàn tất';
      case 'CANCELLED': return 'Đã hủy';
      default: return s;
    }
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'PLACED': return AppColors.secondary;
      case 'PREPARING': return Colors.orange;
      case 'READY': return AppColors.success;
      case 'COMPLETED': return AppColors.textLight;
      case 'CANCELLED': return AppColors.accent;
      default: return AppColors.textLight;
    }
  }

  String? _nextStatus(String current) {
    switch (current) {
      case 'PLACED': return 'PREPARING';
      case 'PREPARING': return 'READY';
      case 'READY': return 'COMPLETED';
      default: return null;
    }
  }

  Future<void> _advanceStatus(Map<String, dynamic> order) async {
    final next = _nextStatus(order['status']);
    if (next == null) return;
    final staff = context.read<StaffProvider>();
    final ok = await staff.updateOrderStatus(order['type'], order['id'], next);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? 'Cập nhật thành công' : (staff.error ?? 'Lỗi')),
        backgroundColor: ok ? AppColors.success : AppColors.accent,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Quản lý đơn hàng'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: reload),
        ],
      ),
      body: Consumer<StaffProvider>(builder: (_, staff, __) {
        return Column(
          children: [
            // Filter chips
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _statuses.map((s) {
                    final selected = staff.filterStatus == s;
                    final count = s == 'ALL'
                        ? staff.allOrders.length
                        : staff.allOrders.where((o) => o['status'] == s).length;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        selected: selected,
                        label: Text('${_statusLabel(s)} ($count)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                              color: selected ? AppColors.white : AppColors.primary,
                            )),
                        backgroundColor: AppColors.background,
                        selectedColor: AppColors.primary,
                        onSelected: (_) => staff.setFilter(s),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            // Orders list
            Expanded(
              child: staff.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : staff.orders.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.receipt_long, size: 64, color: AppColors.textLight.withValues(alpha: 0.5)),
                              const SizedBox(height: 12),
                              const Text('Không có đơn hàng', style: TextStyle(color: AppColors.textLight)),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: () => staff.loadOrders(),
                          child: ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: staff.orders.length,
                            itemBuilder: (_, i) => _OrderCard(
                              order: staff.orders[i],
                              fmt: _fmt,
                              statusLabel: _statusLabel,
                              statusColor: _statusColor,
                              nextStatus: _nextStatus,
                              onAdvance: () => _advanceStatus(staff.orders[i]),
                            ),
                          ),
                        ),
            ),
          ],
        );
      }),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final NumberFormat fmt;
  final String Function(String) statusLabel;
  final Color Function(String) statusColor;
  final String? Function(String) nextStatus;
  final VoidCallback onAdvance;

  const _OrderCard({
    required this.order,
    required this.fmt,
    required this.statusLabel,
    required this.statusColor,
    required this.nextStatus,
    required this.onAdvance,
  });

  @override
  Widget build(BuildContext context) {
    final type = order['type'] as String;
    final status = order['status'] as String;
    final amount = (order['totalAmount'] ?? 0);
    final user = order['user'] as Map<String, dynamic>?;
    final profile = user?['profile'] as Map<String, dynamic>?;
    final customerName = profile?['fullName'] ?? user?['email'] ?? 'N/A';
    final items = order['items'] as List? ?? [];
    final createdAt = DateTime.tryParse(order['createdAt']?.toString() ?? '');
    final timeStr = createdAt != null ? DateFormat('HH:mm').format(createdAt.toLocal()) : '';
    final next = nextStatus(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: type badge + time + status
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: type == 'canteen' ? AppColors.success.withValues(alpha: 0.15) : AppColors.secondary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    type == 'canteen' ? '🍜 Căn tin' : '🛒 Shop',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: type == 'canteen' ? AppColors.success : AppColors.secondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(timeStr, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor(status).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(statusLabel(status),
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: statusColor(status))),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Customer
            Row(
              children: [
                const Icon(Icons.person_outline, size: 16, color: AppColors.textLight),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(customerName,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Items
            ...items.take(3).map((item) {
              final name = type == 'canteen'
                  ? (item['dish']?['name'] ?? 'Món ăn')
                  : (item['variant']?['product']?['name'] ?? 'Sản phẩm');
              final qty = item['quantity'] ?? 1;
              return Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text('• $name x$qty',
                    style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
              );
            }),
            if (items.length > 3)
              Text('+ ${items.length - 3} mục khác...',
                  style: const TextStyle(fontSize: 11, color: AppColors.textLight, fontStyle: FontStyle.italic)),
            const Divider(height: 16),
            // Footer: amount + action button
            Row(
              children: [
                Text(fmt.format(amount),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.accent)),
                const Spacer(),
                if (next != null)
                  ElevatedButton.icon(
                    onPressed: onAdvance,
                    icon: const Icon(Icons.arrow_forward, size: 16),
                    label: Text(statusLabel(next), style: const TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: statusColor(next),
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
