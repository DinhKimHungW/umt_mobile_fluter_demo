import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/order.dart';
import '../../widgets/common_widgets.dart';
import '../review/review_screen.dart';
import 'qr_ticket_screen.dart';

class OrderDetailScreen extends StatelessWidget {
  final dynamic order; // ShopOrder or CanteenOrder
  final bool isShop;

  const OrderDetailScreen({super.key, required this.order, required this.isShop});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
    final dateFmt = DateFormat('dd/MM/yyyy HH:mm');

    final String orderId = order.id;
    final double total = order.totalAmount;
    final String status = order.status;
    final String? qrCode = order.qrCode;
    final DateTime createdAt = order.createdAt;

    return Scaffold(
      appBar: AppBar(
        title: const BoldItalicText('Chi tiết đơn hàng', fontSize: 18, color: AppColors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order header card
            BorderedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [
                        Icon(isShop ? Icons.shopping_bag : Icons.restaurant, size: 20, color: AppColors.primary),
                        const SizedBox(width: 8),
                        BoldItalicText(isShop ? 'Đơn Shop' : 'Đơn Căn tin', fontSize: 15, color: AppColors.primary),
                      ]),
                      StatusBadge(text: _statusText(status), color: _statusColor(status)),
                    ],
                  ),
                  const Divider(height: 20),
                  _infoRow('Mã đơn', orderId.length > 20 ? '${orderId.substring(0, 20)}...' : orderId),
                  _infoRow('Thời gian đặt', dateFmt.format(createdAt)),
                  if (isShop && (order as ShopOrder).paymentMethod != null)
                    _infoRow('Thanh toán', (order as ShopOrder).paymentMethod!),
                  if (!isShop && (order as CanteenOrder).pickupSlot != null) ...[
                    _infoRow('Khung giờ nhận', '${(order as CanteenOrder).pickupSlot!['startTime']} - ${(order as CanteenOrder).pickupSlot!['endTime']}'),
                    _infoRow('Ngày nhận', DateFormat('dd/MM/yyyy').format((order as CanteenOrder).date)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Items list
            const BoldItalicText('Danh sách sản phẩm', fontSize: 15, color: AppColors.primary),
            const SizedBox(height: 8),
            BorderedCard(
              child: Column(
                children: [
                  if (isShop)
                    ...(order as ShopOrder).items.asMap().entries.map((entry) {
                      final i = entry.key;
                      final item = entry.value;
                      return Column(
                        children: [
                          if (i > 0) const Divider(height: 1),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.displayName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                      const SizedBox(height: 2),
                                      Text('x${item.quantity}  ·  ${fmt.format(item.price)}/sp',
                                          style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
                                    ],
                                  ),
                                ),
                                BoldItalicText(fmt.format(item.price * item.quantity), fontSize: 14, color: AppColors.accent),
                              ],
                            ),
                          ),
                        ],
                      );
                    })
                  else
                    ...(order as CanteenOrder).items.asMap().entries.map((entry) {
                      final i = entry.key;
                      final item = entry.value;
                      return Column(
                        children: [
                          if (i > 0) const Divider(height: 1),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.displayName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                      const SizedBox(height: 2),
                                      Text('x${item.quantity}  ·  ${fmt.format(item.price)}/món',
                                          style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
                                    ],
                                  ),
                                ),
                                BoldItalicText(fmt.format(item.price * item.quantity), fontSize: 14, color: AppColors.accent),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Total
            BorderedCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const BoldItalicText('Tổng cộng', fontSize: 16),
                  BoldItalicText(fmt.format(total), fontSize: 18, color: AppColors.accent),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // QR button
            if (qrCode != null)
              SizedBox(
                width: double.infinity,
                child: PillButton(
                  text: 'Xem QR nhận hàng',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => QrTicketScreen(qrCode: qrCode)),
                  ),
                ),
              ),

            // Review button — only for completed shop orders
            if (isShop && status == 'COMPLETED') ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.star_rate_rounded, color: Colors.amber),
                  label: const Text('Đánh giá sản phẩm',
                      style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ReviewScreen(order: order as ShopOrder)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textLight)),
          Flexible(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600), textAlign: TextAlign.end)),
        ],
      ),
    );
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
