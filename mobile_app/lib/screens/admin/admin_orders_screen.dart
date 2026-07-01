import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import 'admin_utils.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  final _searchCtrl = TextEditingController();
  final _qrCtrl = TextEditingController();
  bool _loading = true;
  DateTime _date = DateTime.now();
  String _status = 'PLACED';
  List<dynamic> _orders = [];

  static const _statuses = [
    'PLACED',
    'PREPARING',
    'READY',
    'COMPLETED',
    'CANCELLED'
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _qrCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get(ApiConstants.staffOrders,
          queryParams: {'date': apiDate(_date)});
      if (mounted) setState(() => _orders = asList(res['data']));
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<JsonMap> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _orders.map(asMap).where((order) {
      if (order['status'] != _status) return false;
      if (q.isEmpty) return true;
      return (order['id']?.toString().toLowerCase() ?? '').contains(q) ||
          (order['qrCode']?.toString().toLowerCase() ?? '').contains(q) ||
          userName(order['user']).toLowerCase().contains(q) ||
          userEmail(order['user']).toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() => _date = picked);
    _load();
  }

  Future<void> _updateStatus(JsonMap order) async {
    final next = nextStatus(order['status']?.toString() ?? '');
    if (next == null) return;
    try {
      await ApiService.patch(
        ApiConstants.staffUpdateStatus(
            order['type'].toString(), order['id'].toString()),
        body: {'status': next},
      );
      if (mounted) {
        showAdminSnack(context, 'Đã chuyển sang ${statusLabel(next)}');
      }
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    }
  }

  Future<void> _scanQr() async {
    final code = _qrCtrl.text.trim();
    if (code.isEmpty) return;
    try {
      await ApiService.post(ApiConstants.staffScanQr, body: {'qrCode': code});
      _qrCtrl.clear();
      if (mounted) showAdminSnack(context, 'Quét QR thành công');
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    }
  }

  int _count(String status) =>
      _orders.map(asMap).where((o) => o['status'] == status).length;

  String _itemName(JsonMap item, String type) {
    if (type == 'shop') {
      final variant = asMap(item['variant']);
      final product = asMap(variant['product']);
      final parts = [variant['size'], variant['color']]
          .where((v) => v != null && v.toString().isNotEmpty)
          .map((v) => v.toString())
          .toList();
      return '${product['name'] ?? 'Sản phẩm'}${parts.isEmpty ? '' : ' (${parts.join(', ')})'}';
    }
    return asMap(item['dish'])['name']?.toString() ?? 'Món ăn';
  }

  void _showDetail(JsonMap order) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        final type = order['type']?.toString() ?? 'shop';
        final status = order['status']?.toString() ?? '';
        final next = nextStatus(status);
        final items = asList(order['items']).map(asMap).toList();

        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.82,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                        child:
                            BoldItalicText('Chi tiết đơn hàng', fontSize: 20)),
                    IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close)),
                  ],
                ),
                StatusBadge(
                  text:
                      '${type == 'shop' ? 'Shop' : 'Căn tin'} • ${statusLabel(status)}',
                  color: statusColor(status),
                ),
                const SizedBox(height: 12),
                _InfoRow(label: 'Mã đơn', value: order['id']?.toString() ?? ''),
                _InfoRow(label: 'Khách hàng', value: userName(order['user'])),
                _InfoRow(label: 'Email', value: userEmail(order['user'])),
                _InfoRow(
                    label: 'Thời gian', value: displayTime(order['createdAt'])),
                if (order['qrCode'] != null)
                  _InfoRow(label: 'QR', value: order['qrCode'].toString()),
                if (order['pickupSlot'] != null)
                  _InfoRow(
                    label: 'Khung giờ',
                    value:
                        '${asMap(order['pickupSlot'])['startTime'] ?? ''} - ${asMap(order['pickupSlot'])['endTime'] ?? ''}',
                  ),
                const Divider(height: 24),
                const BoldItalicText('Danh sách món/sản phẩm', fontSize: 16),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final qty = intValue(item['quantity']);
                      final price = doubleValue(item['price']);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(_itemName(item, type),
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('x$qty • ${money(price)}/mục'),
                        trailing: BoldItalicText(money(price * qty),
                            fontSize: 13, color: AppColors.accent),
                      );
                    },
                  ),
                ),
                BorderedCard(
                  margin: EdgeInsets.zero,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const BoldItalicText('Tổng cộng', fontSize: 16),
                      BoldItalicText(money(order['totalAmount']),
                          fontSize: 18, color: AppColors.accent),
                    ],
                  ),
                ),
                if (next != null) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await _updateStatus(order);
                      },
                      icon: const Icon(Icons.arrow_forward),
                      label: Text('Chuyển sang ${statusLabel(next)}'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.event),
                  label: Text(displayDate(_date)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _scanQr,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Xác nhận QR'),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _qrCtrl,
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.qr_code), hintText: 'Nhập mã QR...'),
            onSubmitted: (_) => _scanQr(),
          ),
        ),
        SizedBox(
          height: 54,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: _statuses.map((s) {
              final selected = _status == s;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('${statusLabel(s)} (${_count(s)})'),
                  selected: selected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                      color: selected ? AppColors.white : AppColors.primary,
                      fontWeight: FontWeight.w700),
                  onSelected: (_) => setState(() => _status = s),
                ),
              );
            }).toList(),
          ),
        ),
        AdminSearchField(
            controller: _searchCtrl,
            hintText: 'Tìm ID, QR, tên, email...',
            onChanged: (_) => setState(() {})),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : filtered.isEmpty
                  ? const AdminEmptyState(message: 'Không có đơn hàng')
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final order = filtered[index];
                          final type = order['type']?.toString() ?? 'shop';
                          final status = order['status']?.toString() ?? '';
                          final next = nextStatus(status);
                          return BorderedCard(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: (type == 'shop'
                                              ? AppColors.secondary
                                              : AppColors.success)
                                          .withValues(alpha: 0.12),
                                      child: Icon(
                                          type == 'shop'
                                              ? Icons.shopping_bag_outlined
                                              : Icons.restaurant,
                                          color: type == 'shop'
                                              ? AppColors.secondary
                                              : AppColors.success),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          BoldItalicText(
                                              '${type == 'shop' ? 'Shop' : 'Căn tin'} • ${shortId(order['id'])}',
                                              fontSize: 14),
                                          Text(userName(order['user']),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis),
                                          Text(displayTime(order['createdAt']),
                                              style: const TextStyle(
                                                  color: AppColors.textLight,
                                                  fontSize: 12)),
                                        ],
                                      ),
                                    ),
                                    StatusBadge(
                                        text: statusLabel(status),
                                        color: statusColor(status)),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    BoldItalicText(money(order['totalAmount']),
                                        fontSize: 16, color: AppColors.accent),
                                    const Spacer(),
                                    Text('${asList(order['items']).length} mục',
                                        style: const TextStyle(
                                            color: AppColors.textLight)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () => _showDetail(order),
                                        icon: const Icon(
                                            Icons.visibility_outlined),
                                        label: const Text('Chi tiết'),
                                      ),
                                    ),
                                    if (next != null) ...[
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: () => _updateStatus(order),
                                          icon: const Icon(Icons.arrow_forward,
                                              size: 16),
                                          label: Text(statusLabel(next),
                                              overflow: TextOverflow.ellipsis),
                                        ),
                                      ),
                                    ],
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
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 92,
              child: Text(label,
                  style: const TextStyle(
                      color: AppColors.textLight, fontSize: 12))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
