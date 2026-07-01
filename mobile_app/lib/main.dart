import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'config/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/canteen_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'providers/shop_provider.dart';
import 'providers/staff_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/admin/admin_main_screen.dart';
import 'screens/main_screen.dart';
import 'screens/staff/staff_main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('vi_VN', null);
  runApp(const UMTApp());
}

class UMTApp extends StatelessWidget {
  const UMTApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ShopProvider()),
        ChangeNotifierProvider(create: (_) => CanteenProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => StaffProvider()),
      ],
      child: MaterialApp(
        title: 'UMT Shop',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthGate(),
        routes: {
          '/login': (_) => const LoginScreen(),
          '/main': (_) => const MainScreen(),
          '/staff': (_) => const StaffMainScreen(),
          '/admin': (_) => const AdminMainScreen(),
        },
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isInitializing) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 16),
              Text('Đang tải...', style: TextStyle(color: AppColors.textLight)),
            ],
          ),
        ),
      );
    }

    if (!auth.isLoggedIn) return const LoginScreen();
    if (auth.user?.role == 'ADMIN') return const AdminMainScreen();
    if (auth.user?.role == 'CANTEEN_STAFF') return const StaffMainScreen();
    return const MainScreen();
  }
}
