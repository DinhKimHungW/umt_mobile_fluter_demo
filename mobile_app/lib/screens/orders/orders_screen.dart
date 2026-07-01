import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/order.dart';
import '../../providers/order_provider.dart';
import '../../widgets/common_widgets.dart';
import 'order_detail_screen.dart';
import 'qr_ticket_screen.dart';
import '../review/review_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => OrdersScreenState();
}

class OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _fmt = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => loadOrders());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> loadOrders() async {
    final provider = context.read<OrderProvider>();
    await provider.loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const BoldItalicText('Đơn hàng',
            fontSize: 20, color: AppColors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.white,
          labelColor: AppColors.white,
          unselectedLabelColor: AppColors.white.withValues(alpha: 0.6),
          labelStyle: const TextStyle(
              fontWeight: FontWeight.bold, fontStyle: FontStyle.italic),
          tabs: const [Tab(text: 'Đang xử lý'), Tab(text: 'Lịch sử')],
        ),
      ),
      body: orderProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildActiveTab(orderProvider),
                _buildHistoryTab(orderProvider),
              ],
            ),
    );
  }

  Widget _buildActiveTab(OrderProvider orderProvider) {
    final active = [
      ...orderProvider.activeShopOrders.map((o) => _OrderWrapper.shop(o)),
      ...orderProvider.activeCanteenOrders.map((o) => _OrderWrapper.canteen(o)),
    ];
    if (active.isEmpty) {
      return RefreshIndicator(
        onRefresh: loadOrders,
        child: const SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: 400,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long,
                      size: 64, color: AppColors.textLight),
                  SizedBox(height: 12),
                  Text('Không có đơn hàng đang xử lý',
                      style: TextStyle(color: AppColors.textLight)),
                ],
              ),
            ),
          ),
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

  Widget _buildHistoryTab(OrderProvider orderProvider) {
    final history = [
      ...orderProvider.historyShopOrders.map((o) => _OrderWrapper.shop(o)),
      ...orderProvider.historyCanteenOrders
          .map((o) => _OrderWrapper.canteen(o)),
    ];
    if (history.isEmpty) {
      return const Center(
          child: Text('Chưa có lịch sử đơn hàng',
              style: TextStyle(color: AppColors.textLight)));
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
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OrderDetailScreen(
              order:
                  order.isShop ? order.rawShopOrder! : order.rawCanteenOrder!,
              isShop: order.isShop,
            ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(order.isShop ? Icons.shopping_bag : Icons.restaurant,
                      size: 18, color: AppColors.primary),
                  const SizedBox(width: 6),
                  BoldItalicText(order.isShop ? 'Shop' : 'Căn tin',
                      fontSize: 13, color: AppColors.secondary),
                ],
              ),
              StatusBadge(
                  text: _statusText(order.status),
                  color: _statusColor(order.status)),
            ],
          ),
          const Divider(height: 16),
          // Show first few item names
          ...order.itemNames.take(3).map((name) => Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(name,
                    style: const TextStyle(fontSize: 13),
                    overflow: TextOverflow.ellipsis),
              )),
          if (order.itemCount > 3)
            Text('... +${order.itemCount - 3} sản phẩm khác',
                style:
                    const TextStyle(fontSize: 12, color: AppColors.textLight)),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BoldItalicText(_fmt.format(order.total),
                  fontSize: 16, color: AppColors.accent),
              Text(DateFormat('dd/MM HH:mm').format(order.createdAt),
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textLight)),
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
                  MaterialPageRoute(
                      builder: (_) => QrTicketScreen(qrCode: order.qrCode!)),
                ),
              ),
            ),
          ],
          if (order.status == 'COMPLETED' && order.isShop) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: PillButton(
                text: 'Đánh giá sản phẩm',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReviewScreen(order: order.rawShopOrder!),
                  ),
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
    final orderProvider = context.read<OrderProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận huỷ đơn'),
        content: const Text('Bạn có chắc muốn huỷ đơn hàng này?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Không')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Huỷ đơn',
                  style: TextStyle(color: AppColors.accent))),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    final ok = await orderProvider.cancelOrder(
      order.id,
      isShop: order.isShop,
    );
    if (mounted) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(ok ? 'Đã huỷ đơn hàng' : 'Không thể huỷ đơn'),
          backgroundColor: ok ? AppColors.success : AppColors.accent,
        ),
      );
    }
  }

  String _statusText(String status) {
    switch (status) {
      case 'PLACED':
        return 'Đã đặt';
      case 'PREPARING':
        return 'Đang chuẩn bị';
      case 'READY':
        return 'Sẵn sàng';
      case 'COMPLETED':
        return 'Hoàn thành';
      case 'CANCELLED':
        return 'Đã huỷ';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'PLACED':
        return AppColors.secondary;
      case 'PREPARING':
        return Colors.orange;
      case 'READY':
        return AppColors.success;
      case 'COMPLETED':
        return AppColors.textLight;
      case 'CANCELLED':
        return AppColors.accent;
      default:
        return AppColors.textLight;
    }
  }
}

class _OrderWrapper {
  final String id;
  final String status;
  final double total;
  final int itemCount;
  final List<String> itemNames;
  final DateTime createdAt;
  final String? qrCode;
  final bool isShop;
  final ShopOrder? rawShopOrder;
  final CanteenOrder? rawCanteenOrder;

  _OrderWrapper({
    required this.id,
    required this.status,
    required this.total,
    required this.itemCount,
    required this.itemNames,
    required this.createdAt,
    this.qrCode,
    required this.isShop,
    this.rawShopOrder,
    this.rawCanteenOrder,
  });

  factory _OrderWrapper.shop(ShopOrder o) => _OrderWrapper(
        id: o.id,
        status: o.status,
        total: o.totalAmount,
        itemCount: o.items.length,
        itemNames:
            o.items.map((i) => '${i.displayName} x${i.quantity}').toList(),
        createdAt: o.createdAt,
        qrCode: o.qrCode,
        isShop: true,
        rawShopOrder: o,
      );

  factory _OrderWrapper.canteen(CanteenOrder o) => _OrderWrapper(
        id: o.id,
        status: o.status,
        total: o.totalAmount,
        itemCount: o.items.length,
        itemNames:
            o.items.map((i) => '${i.displayName} x${i.quantity}').toList(),
        createdAt: o.createdAt,
        qrCode: o.qrCode,
        isShop: false,
        rawCanteenOrder: o,
      );
}
