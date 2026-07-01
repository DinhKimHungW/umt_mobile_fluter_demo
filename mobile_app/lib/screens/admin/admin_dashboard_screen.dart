import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import 'admin_utils.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _loading = true;
  List<dynamic> _todayOrders = [];
  List<dynamic> _revenueByDate = [];
  JsonMap _summary = {};
  int _userCount = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final today = apiDate(DateTime.now());
      final results = await Future.wait([
        ApiService.get(ApiConstants.staffOrders, queryParams: {'date': today}),
        ApiService.get(ApiConstants.adminUsers,
            queryParams: {'page': '1', 'limit': '1'}),
        ApiService.get(ApiConstants.adminRevenueReport,
            queryParams: {'type': 'all'}),
      ]);

      final orders = asList(results[0]['data']);
      final userData = asMap(results[1]['data']);
      final reportData = asMap(results[2]['data']);
      if (!mounted) return;
      setState(() {
        _todayOrders = orders.reversed.take(10).toList();
        _userCount = intValue(asMap(userData['pagination'])['total']);
        _summary = asMap(reportData['summary']);
        _revenueByDate = asList(reportData['byDate'])
            .reversed
            .take(14)
            .toList()
            .reversed
            .toList();
      });
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final shopOrders =
        _todayOrders.where((o) => asMap(o)['type'] == 'shop').length;
    final canteenOrders =
        _todayOrders.where((o) => asMap(o)['type'] == 'canteen').length;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(displayDate(DateTime.now()),
              style: const TextStyle(color: AppColors.textLight)),
          const SizedBox(height: 12),
          AdminStatCard(
            icon: Icons.shopping_bag_outlined,
            label: 'Đơn Shop hôm nay',
            value: '$shopOrders',
            color: AppColors.secondary,
          ),
          const SizedBox(height: 10),
          AdminStatCard(
            icon: Icons.restaurant_outlined,
            label: 'Đơn căn tin hôm nay',
            value: '$canteenOrders',
            color: AppColors.success,
          ),
          const SizedBox(height: 10),
          AdminStatCard(
            icon: Icons.people_outline,
            label: 'Người dùng',
            value: '$_userCount',
            color: AppColors.primary,
          ),
          const SizedBox(height: 10),
          AdminStatCard(
            icon: Icons.payments_outlined,
            label: 'Tổng doanh thu',
            value: money(_summary['totalRevenue']),
            color: AppColors.accent,
          ),
          const AdminSectionHeader(title: 'Doanh thu gần đây'),
          if (_revenueByDate.isEmpty)
            const AdminEmptyState(message: 'Chưa có dữ liệu doanh thu')
          else
            ..._revenueByDate.map((row) {
              final data = asMap(row);
              final total = doubleValue(data['total']);
              final maxTotal = _revenueByDate
                  .map((e) => doubleValue(asMap(e)['total']))
                  .fold<double>(0, (a, b) => a > b ? a : b);
              final ratio =
                  maxTotal <= 0 ? 0.0 : (total / maxTotal).clamp(0.0, 1.0);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: BorderedCard(
                  margin: EdgeInsets.zero,
                  borderWidth: 1.5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          BoldItalicText(displayDate(data['date']),
                              fontSize: 14),
                          BoldItalicText(money(total),
                              fontSize: 14, color: AppColors.accent),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 8,
                          color: AppColors.secondary,
                          backgroundColor: AppColors.background,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                          'Shop: ${money(data['shop'])}  •  Căn tin: ${money(data['canteen'])}',
                          style: const TextStyle(
                              color: AppColors.textLight, fontSize: 12)),
                    ],
                  ),
                ),
              );
            }),
          const AdminSectionHeader(title: 'Đơn hàng hôm nay'),
          if (_todayOrders.isEmpty)
            const AdminEmptyState(message: 'Chưa có đơn hàng hôm nay')
          else
            ..._todayOrders.map((order) => _OrderTile(order: asMap(order))),
        ],
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final JsonMap order;

  const _OrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    final type = order['type'] == 'shop' ? 'Shop' : 'Căn tin';
    final color =
        order['type'] == 'shop' ? AppColors.secondary : AppColors.success;
    final status = order['status']?.toString() ?? '';

    return BorderedCard(
      margin: const EdgeInsets.only(bottom: 10),
      borderWidth: 1.5,
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(
                order['type'] == 'shop'
                    ? Icons.shopping_bag_outlined
                    : Icons.restaurant,
                color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BoldItalicText('$type • ${shortId(order['id'])}', fontSize: 14),
                const SizedBox(height: 2),
                Text(userName(order['user']),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(displayTime(order['createdAt']),
                    style: const TextStyle(
                        color: AppColors.textLight, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusBadge(
                  text: statusLabel(status), color: statusColor(status)),
              const SizedBox(height: 6),
              BoldItalicText(money(order['totalAmount']),
                  fontSize: 13, color: AppColors.accent),
            ],
          ),
        ],
      ),
    );
  }
}
