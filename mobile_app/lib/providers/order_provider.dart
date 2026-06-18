import 'dart:async';
import 'package:flutter/material.dart';
import '../config/constants.dart';
import '../models/order.dart';
import '../services/api_service.dart';

/// Manages shop + canteen orders for the current user.
/// Automatically polls the server every [pollingInterval] while there
/// are orders in an active (non-terminal) state.
class OrderProvider extends ChangeNotifier {
  static const Duration pollingInterval = Duration(seconds: 30);

  // ── Data ────────────────────────────────────────────────────────────────────
  List<ShopOrder> _shopOrders = [];
  List<CanteenOrder> _canteenOrders = [];

  // ── State ───────────────────────────────────────────────────────────────────
  bool _isLoading = false;
  String? _error;
  Timer? _pollTimer;

  // ── Getters ─────────────────────────────────────────────────────────────────
  List<ShopOrder> get shopOrders => _shopOrders;
  List<CanteenOrder> get canteenOrders => _canteenOrders;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<ShopOrder> get activeShopOrders => _shopOrders
      .where((o) => _isActiveStatus(o.status))
      .toList();

  List<ShopOrder> get historyShopOrders => _shopOrders
      .where((o) => !_isActiveStatus(o.status))
      .toList();

  List<CanteenOrder> get activeCanteenOrders => _canteenOrders
      .where((o) => _isActiveStatus(o.status))
      .toList();

  List<CanteenOrder> get historyCanteenOrders => _canteenOrders
      .where((o) => !_isActiveStatus(o.status))
      .toList();

  bool get hasActiveOrders =>
      _shopOrders.any((o) => _isActiveStatus(o.status)) ||
      _canteenOrders.any((o) => _isActiveStatus(o.status));

  // ── Lifecycle ────────────────────────────────────────────────────────────────

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }

  // ── Public API ───────────────────────────────────────────────────────────────

  /// Full load (shows spinner). Call when navigating to the orders screen.
  Future<void> loadOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    await _fetchOrders();
    _isLoading = false;
    notifyListeners();
    _syncPolling();
  }

  /// Silent background refresh (no spinner). Used by the poll timer.
  Future<void> silentRefresh() async {
    await _fetchOrders();
    notifyListeners();
    _syncPolling();
  }

  /// Cancel an order. Returns true on success and reloads orders.
  Future<bool> cancelOrder(String orderId, {bool isShop = true}) async {
    try {
      await ApiService.post(ApiConstants.cancelOrder(orderId), body: {});
      await loadOrders();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }

  /// Start periodic polling. Safe to call multiple times — idempotent.
  void startPolling() {
    if (_pollTimer != null && _pollTimer!.isActive) return;
    _pollTimer = Timer.periodic(pollingInterval, (_) => silentRefresh());
  }

  /// Stop periodic polling.
  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  // ── Private helpers ──────────────────────────────────────────────────────────

  Future<void> _fetchOrders() async {
    try {
      final res = await ApiService.get(ApiConstants.myOrders);
      final data = res['data'] ?? {};
      _shopOrders = ((data['shopOrders'] ?? []) as List)
          .map((e) => ShopOrder.fromJson(e))
          .toList();
      _canteenOrders = ((data['canteenOrders'] ?? []) as List)
          .map((e) => CanteenOrder.fromJson(e))
          .toList();
    } on ApiException catch (e) {
      _error = e.message;
    }
  }

  /// Start polling if there are active orders; stop it otherwise.
  void _syncPolling() {
    if (hasActiveOrders) {
      startPolling();
    } else {
      stopPolling();
    }
  }

  static bool _isActiveStatus(String status) =>
      status == 'PLACED' || status == 'PREPARING' || status == 'READY';
}
