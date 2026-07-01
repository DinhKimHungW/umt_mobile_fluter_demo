import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../models/banner.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/shop_provider.dart';
import '../../providers/canteen_provider.dart';
import '../../providers/order_provider.dart';
import 'shop/home_screen.dart';
import 'cart/cart_screen.dart';
import 'canteen/menu_screen.dart';
import 'orders/orders_screen.dart';
import 'profile/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  ShopProvider? _shopProvider;
  bool _bannerShown = false;

  late final _screens = <Widget>[
    const HomeScreen(),
    const CartScreen(),
    const MenuScreen(),
    const OrdersScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _shopProvider = context.read<ShopProvider>();
      _shopProvider!.addListener(_onShopUpdate);
      context.read<CartProvider>().loadCart();
      _shopProvider!.loadAll();
      context.read<OrderProvider>().loadOrders();
    });
  }

  void _onShopUpdate() {
    if (_bannerShown) return;
    final shop = _shopProvider;
    if (shop == null) return;
    if (!shop.isLoading && shop.banners.isNotEmpty && mounted) {
      _bannerShown = true;
      _showBannerDialog(shop.banners);
    }
  }

  @override
  void dispose() {
    _shopProvider?.removeListener(_onShopUpdate);
    super.dispose();
  }

  void _showBannerDialog(List<AppBanner> banners) {
    final controller = PageController();
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  color: AppColors.white,
                  constraints: const BoxConstraints(maxHeight: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: banners.length == 1
                            ? _buildBannerItem(banners.first)
                            : _buildBannerPageView(banners, controller),
                      ),
                      if (banners.length > 1)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12, top: 8),
                          child: _BannerIndicator(
                            count: banners.length,
                            controller: controller,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: -12,
                right: -12,
                child: Material(
                  color: AppColors.accent,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Đóng',
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon:
                        const Icon(Icons.close, color: Colors.white, size: 18),
                    constraints:
                        const BoxConstraints.tightFor(width: 32, height: 32),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBannerItem(AppBanner banner) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: Image.network(
            ApiConstants.imageProxy(banner.imageUrl),
            width: double.infinity,
            height: 280,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 280,
              color: AppColors.background,
              child:
                  const Icon(Icons.image, size: 64, color: AppColors.textLight),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            banner.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
              color: AppColors.primary,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildBannerPageView(
      List<AppBanner> banners, PageController controller) {
    return SizedBox(
      height: 340,
      child: PageView.builder(
        controller: controller,
        itemCount: banners.length,
        itemBuilder: (_, i) => _buildBannerItem(banners[i]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.06,
              child: Image.asset(
                'assets/images/umt_background.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          IndexedStack(index: _currentIndex, children: _screens),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
                color: Colors.black26, blurRadius: 8, offset: Offset(0, -2))
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) {
            setState(() => _currentIndex = i);
            if (i == 1) context.read<CartProvider>().loadCart();
            if (i == 2) {
              context.read<CanteenProvider>().loadForDate(DateTime.now());
            }
            if (i == 3) context.read<OrderProvider>().loadOrders();
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.primary,
          selectedItemColor: AppColors.white,
          unselectedItemColor: AppColors.white.withValues(alpha: 0.5),
          selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
              fontSize: 11),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          items: [
            const BottomNavigationBarItem(
                icon: Icon(Icons.home), label: 'Trang chủ'),
            BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.shopping_cart),
                  Consumer<CartProvider>(builder: (_, cart, __) {
                    final count = cart.itemCount;
                    if (count == 0) return const SizedBox.shrink();
                    return Positioned(
                      right: -8,
                      top: -6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                            color: AppColors.accent, shape: BoxShape.circle),
                        child: Text('$count',
                            style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ),
                    );
                  }),
                ],
              ),
              label: 'Giỏ hàng',
            ),
            const BottomNavigationBarItem(
                icon: Icon(Icons.restaurant_menu), label: 'Căn tin'),
            const BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long), label: 'Đơn hàng'),
            const BottomNavigationBarItem(
                icon: Icon(Icons.person), label: 'Tài khoản'),
          ],
        ),
      ),
    );
  }
}

class _BannerIndicator extends StatefulWidget {
  final int count;
  final PageController controller;
  const _BannerIndicator({required this.count, required this.controller});

  @override
  State<_BannerIndicator> createState() => _BannerIndicatorState();
}

class _BannerIndicatorState extends State<_BannerIndicator> {
  int _current = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onPageChanged);
  }

  void _onPageChanged() {
    final page = widget.controller.page?.round() ?? 0;
    if (page != _current) setState(() => _current = page);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onPageChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.count, (i) {
        return Container(
          width: i == _current ? 20 : 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: i == _current
                ? AppColors.primary
                : AppColors.textLight.withAlpha(80),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
