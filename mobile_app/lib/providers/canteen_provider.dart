import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/constants.dart';
import '../models/canteen.dart';
import '../services/api_service.dart';

class CanteenProvider extends ChangeNotifier {
  // ── Data ────────────────────────────────────────────────────────────────────
  List<MenuDay> _menuDays = [];
  List<PickupSlot> _slots = [];

  // ── State ───────────────────────────────────────────────────────────────────
  bool _isLoading = false;
  bool _isOrdering = false;
  String? _error;
  DateTime _currentWeekStart = _getWeekStart(DateTime.now());

  // ── Getters ─────────────────────────────────────────────────────────────────
  List<MenuDay> get menuDays => _menuDays;
  List<PickupSlot> get slots => _slots;
  bool get isLoading => _isLoading;
  bool get isOrdering => _isOrdering;
  String? get error => _error;
  DateTime get currentWeekStart => _currentWeekStart;

  /// Return the MenuDay for a specific date, or null if not in menu.
  MenuDay? menuForDate(DateTime date) {
    final fmt = DateFormat('yyyy-MM-dd');
    final target = fmt.format(date);
    try {
      return _menuDays.firstWhere((m) => fmt.format(m.date) == target);
    } catch (_) {
      return null;
    }
  }

  // ── Public API ───────────────────────────────────────────────────────────────

  /// Load menu for the week containing [date] + load slots.
  Future<void> loadForDate(DateTime date) async {
    final newWeekStart = _getWeekStart(date);

    // Only reload menu from server if we've moved to a different week
    final menuNeedsReload =
        _menuDays.isEmpty ||
        newWeekStart != _currentWeekStart;

    _currentWeekStart = newWeekStart;
    _isLoading = true;
    _error = null;
    notifyListeners();

    final futures = <Future>[];
    if (menuNeedsReload) futures.add(_fetchMenu(newWeekStart));
    if (_slots.isEmpty) futures.add(_fetchSlots());

    await Future.wait(futures);

    _isLoading = false;
    notifyListeners();
  }

  /// Force-reload menu for the current week (pull-to-refresh).
  Future<void> reloadMenu() async {
    _isLoading = true;
    notifyListeners();
    await _fetchMenu(_currentWeekStart);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> reloadSlots() async {
    _error = null;
    await _fetchSlots();
    notifyListeners();
  }

  /// Place a canteen order.
  /// Returns the order data map on success, null on failure.
  Future<Map<String, dynamic>?> placeOrder({
    required PickupSlot slot,
    required DateTime date,
    required Map<String, int> quantities, // dishId → qty
  }) async {
    _isOrdering = true;
    _error = null;
    notifyListeners();

    try {
      final items = quantities.entries
          .where((e) => e.value > 0)
          .map((e) => {'dishId': e.key, 'quantity': e.value})
          .toList();

      final res = await ApiService.post(ApiConstants.canteenOrders, body: {
        'pickupSlotId': slot.id,
        'date': DateFormat('yyyy-MM-dd').format(date),
        'items': items,
      });

      _isOrdering = false;
      notifyListeners();
      return res['data'] as Map<String, dynamic>?;
    } on ApiException catch (e) {
      _error = e.message;
      _isOrdering = false;
      notifyListeners();
      return null;
    }
  }

  // ── Private helpers ──────────────────────────────────────────────────────────

  Future<void> _fetchMenu(DateTime weekStart) async {
    try {
      final fmt = DateFormat('yyyy-MM-dd');
      final endOfWeek = weekStart.add(const Duration(days: 6));
      final res = await ApiService.get(
        '${ApiConstants.canteenMenu}?startDate=${fmt.format(weekStart)}&endDate=${fmt.format(endOfWeek)}',
      );
      final list = (res['data'] as List?) ?? [];
      _menuDays = list.map((e) => MenuDay.fromJson(e)).toList();
    } catch (_) {}
  }

  Future<void> _fetchSlots() async {
    try {
      final res = await ApiService.get(ApiConstants.canteenSlots);
      _slots = ((res['data'] as List?) ?? [])
          .map((e) => PickupSlot.fromJson(e))
          .toList();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = e.toString();
    }
  }

  static DateTime _getWeekStart(DateTime date) {
    return DateTime(date.year, date.month, date.day)
        .subtract(Duration(days: date.weekday - 1));
  }
}
