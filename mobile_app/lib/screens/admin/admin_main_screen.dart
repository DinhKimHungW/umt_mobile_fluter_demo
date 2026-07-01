import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common_widgets.dart';
import 'admin_banners_screen.dart';
import 'admin_categories_screen.dart';
import 'admin_config_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_dishes_screen.dart';
import 'admin_menu_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_products_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_reviews_screen.dart';
import 'admin_users_screen.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminModule {
  final String title;
  final IconData icon;
  final Widget Function() builder;

  const _AdminModule(this.title, this.icon, this.builder);
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _index = 0;

  late final List<_AdminModule> _modules = [
    _AdminModule('Dashboard', Icons.dashboard_outlined,
        () => const AdminDashboardScreen()),
    _AdminModule('Đơn hàng', Icons.receipt_long_outlined,
        () => const AdminOrdersScreen()),
    _AdminModule(
        'Người dùng', Icons.people_outline, () => const AdminUsersScreen()),
    _AdminModule('Danh mục', Icons.category_outlined,
        () => const AdminCategoriesScreen()),
    _AdminModule('Sản phẩm', Icons.inventory_2_outlined,
        () => const AdminProductsScreen()),
    _AdminModule('Món ăn', Icons.restaurant_menu_outlined,
        () => const AdminDishesScreen()),
    _AdminModule(
        'Thực đơn', Icons.event_note_outlined, () => const AdminMenuScreen()),
    _AdminModule(
        'Banner', Icons.image_outlined, () => const AdminBannersScreen()),
    _AdminModule('Đánh giá', Icons.star_border_outlined,
        () => const AdminReviewsScreen()),
    _AdminModule(
        'Cấu hình', Icons.settings_outlined, () => const AdminConfigScreen()),
    _AdminModule(
        'Báo cáo', Icons.bar_chart_outlined, () => const AdminReportsScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final module = _modules[_index];

    return Scaffold(
      appBar: AppBar(
        title:
            BoldItalicText(module.title, fontSize: 20, color: AppColors.white),
        actions: [
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/login', (_) => false);
              }
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                color: AppColors.primary,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BoldItalicText('UMT Admin',
                        color: AppColors.white, fontSize: 22),
                    const SizedBox(height: 8),
                    Text(auth.user?.profile?.fullName ?? auth.user?.email ?? '',
                        style: const TextStyle(color: AppColors.white)),
                    Text(auth.user?.email ?? '',
                        style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.72),
                            fontSize: 12)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _modules.length,
                  itemBuilder: (context, i) {
                    final m = _modules[i];
                    final selected = i == _index;
                    return ListTile(
                      selected: selected,
                      selectedColor: AppColors.secondary,
                      selectedTileColor:
                          AppColors.secondary.withValues(alpha: 0.08),
                      leading: Icon(m.icon),
                      title: Text(m.title,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      onTap: () {
                        setState(() => _index = i);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: KeyedSubtree(
        key: ValueKey(module.title),
        child: module.builder(),
      ),
    );
  }
}
