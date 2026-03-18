import 'package:flutter/material.dart';
import '../../config/theme.dart';
import 'staff_orders_screen.dart';
import 'staff_scan_qr_screen.dart';
import 'staff_menu_screen.dart';
import '../profile/profile_screen.dart';

class StaffMainScreen extends StatefulWidget {
  const StaffMainScreen({super.key});

  @override
  State<StaffMainScreen> createState() => _StaffMainScreenState();
}

class _StaffMainScreenState extends State<StaffMainScreen> {
  int _currentIndex = 0;
  final _ordersKey = GlobalKey<StaffOrdersScreenState>();

  late final _screens = <Widget>[
    StaffOrdersScreen(key: _ordersKey),
    const StaffScanQrScreen(),
    const StaffMenuScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, -2))],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) {
            setState(() => _currentIndex = i);
            if (i == 0) _ordersKey.currentState?.reload();
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.primary,
          selectedItemColor: AppColors.white,
          unselectedItemColor: AppColors.white.withValues(alpha: 0.5),
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontStyle: FontStyle.italic, fontSize: 11),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Đơn hàng'),
            BottomNavigationBarItem(icon: Icon(Icons.qr_code_scanner), label: 'Quét QR'),
            BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: 'Thực đơn'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Tài khoản'),
          ],
        ),
      ),
    );
  }
}
