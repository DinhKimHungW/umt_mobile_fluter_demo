import 'dart:async';
import 'package:flutter/material.dart';
import '../config/constants.dart';
import '../services/api_service.dart';

class StaffProvider extends ChangeNotifier {
  // ─── Orders ────────────────────────────────────────────────────
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = false;
  String? _error;
  String _filterStatus = 'ALL';

  // ─── Menu ──────────────────────────────────────────────────────
  List<Map<String, dynamic>> _menuDays = [];
  bool _menuLoading = false;
  String? _menuError;

  // ─── Polling ───────────────────────────────────────────────────
  Timer? _pollTimer;

  StaffProvider() {
    _startPolling();
  }

  // ─── Getters ───────────────────────────────────────────────────
  List<Map<String, dynamic>> get orders {
    if (_filterStatus == 'ALL') return _orders;
    return _orders.where((o) => o['status'] == _filterStatus).toList();
  }

  List<Map<String, dynamic>> get allOrders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get filterStatus => _filterStatus;

  List<Map<String, dynamic>> get menuDays => _menuDays;
  bool get menuLoading => _menuLoading;
  String? get menuError => _menuError;

  // ─── Polling ───────────────────────────────────────────────────
  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 30), (_) => loadOrders());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  // ─── Orders ────────────────────────────────────────────────────
  void setFilter(String status) {
    _filterStatus = status;
    notifyListeners();
  }

  Future<void> loadOrders({String? date}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final d = date ?? _dateStr(DateTime.now());
      final res = await ApiService.get(
        ApiConstants.staffOrders,
        queryParams: {'date': d},
      );
      final data = res['data'];
      _orders = (data is List) ? data.cast<Map<String, dynamic>>() : [];
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  // ─── Menu ──────────────────────────────────────────────────────
  Future<void> loadMenu() async {
    _menuLoading = true;
    _menuError = null;
    notifyListeners();
    try {
      final start = _weekStart();
      final end = start.add(const Duration(days: 6));
      final res = await ApiService.get(
        ApiConstants.staffMenu,
        queryParams: {
          'startDate': _dateStr(start),
          'endDate': _dateStr(end),
        },
      );
      final data = res['data'];
      _menuDays = (data is List) ? data.cast<Map<String, dynamic>>() : [];
    } catch (e) {
      _menuError = e.toString();
    }
    _menuLoading = false;
    notifyListeners();
  }

  // ─── Operations ────────────────────────────────────────────────
  Future<bool> updateOrderStatus(String type, String id, String newStatus) async {
    try {
      await ApiService.patch(
        ApiConstants.staffUpdateStatus(type, id),
        body: {'status': newStatus},
      );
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
      // Reload menu to sync with server
      await loadMenu();
      return true;
    } catch (e) {
      _menuError = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ─── Helpers ───────────────────────────────────────────────────
  String _dateStr(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  DateTime _weekStart() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
  }
}

