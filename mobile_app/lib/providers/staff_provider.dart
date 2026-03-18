import 'package:flutter/material.dart';
import '../config/constants.dart';
import '../services/api_service.dart';

class StaffProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = false;
  String? _error;
  String _filterStatus = 'ALL';

  List<Map<String, dynamic>> get orders {
    if (_filterStatus == 'ALL') return _orders;
    return _orders.where((o) => o['status'] == _filterStatus).toList();
  }

  List<Map<String, dynamic>> get allOrders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get filterStatus => _filterStatus;

  void setFilter(String status) {
    _filterStatus = status;
    notifyListeners();
  }

  Future<void> loadOrders({String? date}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final d = date ?? DateTime.now().toIso8601String().substring(0, 10);
      final res = await ApiService.get(ApiConstants.staffOrders, queryParams: {'date': d});
      final data = res['data'];
      _orders = (data is List) ? data.cast<Map<String, dynamic>>() : [];
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateOrderStatus(String type, String id, String newStatus) async {
    try {
      await ApiService.patch(
        ApiConstants.staffUpdateStatus(type, id),
        body: {'status': newStatus},
      );
      // Update local state
      final idx = _orders.indexWhere((o) => o['id'] == id);
      if (idx != -1) {
        _orders[idx] = {..._orders[idx], 'status': newStatus};
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>?> scanQr(String qrCode) async {
    try {
      final res = await ApiService.post(
        ApiConstants.staffScanQr,
        body: {'qrCode': qrCode},
      );
      await loadOrders();
      return res['data'] as Map<String, dynamic>?;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> toggleSoldOut(String menuDayDishId, bool isSoldOut) async {
    try {
      await ApiService.patch(
        ApiConstants.staffToggleSoldOut(menuDayDishId),
        body: {'isSoldOut': isSoldOut},
      );
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
