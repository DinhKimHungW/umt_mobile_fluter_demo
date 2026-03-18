import 'package:flutter/material.dart';
import '../config/constants.dart';
import '../models/cart.dart';
import '../services/api_service.dart';

class CartProvider extends ChangeNotifier {
  Cart? _cart;
  bool _isLoading = false;

  Cart? get cart => _cart;
  bool get isLoading => _isLoading;
  int get itemCount => _cart?.items.length ?? 0;

  Future<void> loadCart() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await ApiService.get(ApiConstants.cart);
      _cart = Cart.fromJson(res['data']);
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addToCart(String variantId, int quantity) async {
    try {
      await ApiService.post(ApiConstants.cart, body: {
        'variantId': variantId,
        'quantity': quantity,
      });
      await loadCart();
      return true;
    } on ApiException {
      return false;
    }
  }

  Future<void> updateItem(String itemId, int quantity) async {
    try {
      await ApiService.patch(ApiConstants.cartItem(itemId), body: {'quantity': quantity});
      await loadCart();
    } catch (_) {}
  }

  Future<void> removeItem(String itemId) async {
    try {
      await ApiService.delete(ApiConstants.cartItem(itemId));
      await loadCart();
    } catch (_) {}
  }

  Future<Map<String, dynamic>?> checkout(String paymentMethod) async {
    try {
      final res = await ApiService.post(ApiConstants.shopCheckout, body: {'paymentMethod': paymentMethod});
      await loadCart();
      final data = res['data'];
      if (data is Map<String, dynamic>) return data;
      return null;
    } catch (_) {
      return null;
    }
  }

  void clear() {
    _cart = null;
    notifyListeners();
  }
}
