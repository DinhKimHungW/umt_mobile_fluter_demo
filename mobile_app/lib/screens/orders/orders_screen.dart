import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/order.dart';
import '../../config/constants.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import 'qr_ticket_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => OrdersScreenState();
}

class OrdersScreenState extends State<OrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _fmt = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
  List<ShopOrder> _shopOrders = [];
  List<CanteenOrder> _canteenOrders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    loadOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> loadOrders() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get(ApiConstants.myOrders);
      final data = res['data'] ?? {};
      _shopOrders = ((data['shopOrders'] ?? []) as List).map((e) => ShopOrder.fromJson(e)).toList();
      _canteenOrders = ((data['canteenOrders'] ?? []) as List).map((e) => CanteenOrder.fromJson(e)).toList();
    } catch (_) {}
    setState(() => _loading = false);
  }

  List<ShopOrder> get _activeShop => _shopOrders
      .where((o) => o.status == 'PLACED' || o.status == 'PREPARING' || o.status == 'READY')
      .toList();

  List<ShopOrder> get _historyShop => _shopOrders
      .where((o) => o.status == 'COMPLETED' || o.status == 'CANCELLED')
      .toList();

  List<CanteenOrder> get _activeCanteen => _canteenOrders
      .where((o) => o.status == 'PLACED' || o.status == 'PREPARING' || o.status == 'READY')
      .toList();

  List<CanteenOrder> get _historyCanteen => _canteenOrders
      .where((o) => o.status == 'COMPLETED' || o.status == 'CANCELLED')
      .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const BoldItalicText('Đơn hàng', fontSize: 20, color: AppColors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.white,
          labelColor: AppColors.white,
          unselectedLabelColor: AppColors.white.withValues(alpha: 0.6),
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontStyle: FontStyle.italic),
          tabs: const [Tab(text: 'Đang xử lý'), Tab(text: 'Lịch sử')],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildActiveTab(),
                _buildHistoryTab(),
              ],
            ),
    );
  }

  Widget _buildActiveTab() {
    final active = [..._activeShop.map((o) => _OrderWrapper.shop(o)), ..._activeCanteen.map((o) => _OrderWrapper.canteen(o))];
    if (active.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 64, color: AppColors.textLight),
            SizedBox(height: 12),
            Text('Không có đơn hàng đang xử lý', style: TextStyle(color: AppColors.textLight)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: loadOrders,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: active.length,
        itemBuilder: (context, i) => _buildOrderCard(active[i]),
      ),
    );
  }

  Widget _buildHistoryTab() {
    final history = [..._historyShop.map((o) => _OrderWrapper.shop(o)), ..._historyCanteen.map((o) => _OrderWrapper.canteen(o))];
    if (history.isEmpty) {
      return const Center(child: Text('Chưa có lịch sử đơn hàng', style: TextStyle(color: AppColors.textLight)));
    }
    return RefreshIndicator(
      onRefresh: loadOrders,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: history.length,
        itemBuilder: (context, i) => _buildOrderCard(history[i]),
      ),
    );
  }

  Widget _buildOrderCard(_OrderWrapper order) {
    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(order.isShop ? Icons.shopping_bag : Icons.restaurant, size: 18, color: AppColors.primary),
                  const SizedBox(width: 6),
                  BoldItalicText(order.isShop ? 'Shop' : 'Căn tin', fontSize: 13, color: AppColors.secondary),
                ],
              ),
              StatusBadge(text: _statusText(order.status), color: _statusColor(order.status)),
            ],
          ),
          const Divider(height: 16),
          BoldItalicText('${order.itemCount} sản phẩm', fontSize: 13),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BoldItalicText(_fmt.format(order.total), fontSize: 16, color: AppColors.accent),
              Text(DateFormat('dd/MM HH:mm').format(order.createdAt),
                  style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
            ],
          ),
          if (order.qrCode != null) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: PillButton(
                text: 'Xem QR nhận hàng',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => QrTicketScreen(qrCode: order.qrCode!)),
                ),
              ),
            ),
          ],
          if (order.status == 'PLACED') ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: PillButton(
                text: 'Huỷ đơn',
                backgroundColor: AppColors.accent,
                onPressed: () => _cancelOrder(order),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _cancelOrder(_OrderWrapper order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận huỷ đơn'),
        content: const Text('Bạn có chắc muốn huỷ đơn hàng này?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Không')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Huỷ đơn', style: TextStyle(color: AppColors.accent))),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ApiService.post(ApiConstants.cancelOrder(order.id), body: {});
      loadOrders();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã huỷ đơn hàng'), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: AppColors.accent),
        );
      }
    }
  }

  String _statusText(String status) {
    switch (status) {
      case 'PLACED': return 'Đã đặt';
      case 'PREPARING': return 'Đang chuẩn bị';
      case 'READY': return 'Sẵn sàng';
      case 'COMPLETED': return 'Hoàn thành';
      case 'CANCELLED': return 'Đã huỷ';
      default: return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'PLACED': return AppColors.secondary;
      case 'PREPARING': return Colors.orange;
      case 'READY': return AppColors.success;
      case 'COMPLETED': return AppColors.textLight;
      case 'CANCELLED': return AppColors.accent;
      default: return AppColors.textLight;
    }
  }
}

class _OrderWrapper {
  final String id;
  final String status;
  final double total;
  final int itemCount;
  final DateTime createdAt;
  final String? qrCode;
  final bool isShop;

  _OrderWrapper({
    required this.id,
    required this.status,
    required this.total,
    required this.itemCount,
    required this.createdAt,
    this.qrCode,
    required this.isShop,
  });

  factory _OrderWrapper.shop(ShopOrder o) => _OrderWrapper(
        id: o.id,
        status: o.status,
        total: o.totalAmount,
        itemCount: o.items.length,
        createdAt: o.createdAt,
        qrCode: o.qrCode,
        isShop: true,
      );

  factory _OrderWrapper.canteen(CanteenOrder o) => _OrderWrapper(
        id: o.id,
        status: o.status,
        total: o.totalAmount,
        itemCount: o.items.length,
        createdAt: o.createdAt,
        qrCode: o.qrCode,
        isShop: false,
      );
}
