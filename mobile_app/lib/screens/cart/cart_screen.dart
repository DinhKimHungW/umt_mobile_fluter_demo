import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/common_widgets.dart';
import '../orders/qr_ticket_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _fmt = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartProvider>().loadCart();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    final cart = cartProvider.cart;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const BoldItalicText('Giỏ hàng',
            fontSize: 20, color: AppColors.white),
      ),
      body: cartProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : cart == null || cart.items.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_cart_outlined,
                          size: 80, color: AppColors.textLight),
                      SizedBox(height: 16),
                      Text('Giỏ hàng trống',
                          style: TextStyle(
                              color: AppColors.textLight, fontSize: 16)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 120),
                  itemCount: cart.items.length,
                  itemBuilder: (context, index) {
                    final item = cart.items[index];
                    final product = item.product;
                    final variant = item.variant;
                    final price = (product?.basePrice ?? 0) +
                        (variant?.priceModifier ?? 0);

                    return BorderedCard(
                      child: Row(
                        children: [
                          ProductImage(
                            imageUrl: product?.imageUrl,
                            width: 80,
                            height: 80,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                BoldItalicText(product?.name ?? 'Sản phẩm',
                                    fontSize: 14, maxLines: 2),
                                const SizedBox(height: 2),
                                if (variant?.size != null ||
                                    variant?.color != null)
                                  Text(
                                    [variant?.size, variant?.color]
                                        .where((s) => s != null)
                                        .join(' - '),
                                    style: const TextStyle(
                                        color: AppColors.textLight,
                                        fontSize: 12),
                                  ),
                                const SizedBox(height: 4),
                                BoldItalicText(_fmt.format(price),
                                    fontSize: 14, color: AppColors.accent),
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: AppColors.accent),
                                onPressed: () =>
                                    cartProvider.removeItem(item.id),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(color: AppColors.primary),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onTap: item.quantity > 1
                                          ? () => cartProvider.updateItem(
                                              item.id, item.quantity - 1)
                                          : null,
                                      child: const Padding(
                                        padding: EdgeInsets.all(6),
                                        child: Icon(Icons.remove, size: 16),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                      child: Text('${item.quantity}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold)),
                                    ),
                                    InkWell(
                                      onTap: () => cartProvider.updateItem(
                                          item.id, item.quantity + 1),
                                      child: const Padding(
                                        padding: EdgeInsets.all(6),
                                        child: Icon(Icons.add, size: 16),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
      bottomNavigationBar: cart != null && cart.items.isNotEmpty
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, -2))
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const BoldItalicText('Tổng cộng', fontSize: 18),
                        BoldItalicText(_fmt.format(cart.totalAmount),
                            fontSize: 20, color: AppColors.accent),
                      ],
                    ),
                    const SizedBox(height: 12),
                    PillButton(
                      text: 'Thanh toán',
                      onPressed: _showCheckoutDialog,
                      backgroundColor: AppColors.primary,
                      width: double.infinity,
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  void _showCheckoutDialog() {
    String method = 'CASH';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setModalState) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BoldItalicText('Chọn phương thức thanh toán',
                    fontSize: 18),
                const SizedBox(height: 16),
                // COD - active
                RadioGroup<String>(
                  groupValue: method,
                  onChanged: (v) {
                    if (v != null) {
                      setModalState(() => method = v);
                    }
                  },
                  child: Column(
                    children: [
                      const RadioListTile<String>(
                        value: 'CASH',
                        title: Text('Tiền mặt (COD)'),
                        secondary: Icon(Icons.money, color: AppColors.primary),
                        activeColor: AppColors.primary,
                      ),
                      // Banking - maintenance
                      RadioListTile<String>(
                        value: 'BANKING',
                        enabled: false,
                        title: const Text('Chuyển khoản ngân hàng',
                            style: TextStyle(color: AppColors.textLight)),
                        subtitle: const Text('Đang bảo trì',
                            style: TextStyle(
                                color: AppColors.accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                        secondary: Icon(Icons.account_balance,
                            color: Colors.grey[400]),
                      ),
                      // E-Wallet - maintenance
                      RadioListTile<String>(
                        value: 'E_WALLET',
                        enabled: false,
                        title: const Text('Ví điện tử',
                            style: TextStyle(color: AppColors.textLight)),
                        subtitle: const Text('Đang bảo trì',
                            style: TextStyle(
                                color: AppColors.accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                        secondary: Icon(Icons.account_balance_wallet,
                            color: Colors.grey[400]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PillButton(
                  text: 'Xác nhận thanh toán',
                  width: double.infinity,
                  onPressed: () async {
                    Navigator.pop(ctx);
                    final orderData =
                        await context.read<CartProvider>().checkout(method);
                    if (mounted) {
                      if (orderData != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Đặt hàng thành công!'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                        final qrCode = orderData['qrCode'] as String?;
                        if (qrCode != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => QrTicketScreen(qrCode: qrCode),
                            ),
                          );
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Thanh toán thất bại'),
                            backgroundColor: AppColors.accent,
                          ),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          );
        });
      },
    );
  }
}
