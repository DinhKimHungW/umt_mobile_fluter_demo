import 'package:flutter/material.dart';
import '../config/constants.dart';
import '../models/banner.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ShopProvider extends ChangeNotifier {
  // ── Data ────────────────────────────────────────────────────────────────────
  List<AppBanner> _banners = [];
  List<Category> _categories = [];
  List<Product> _featuredProducts = [];
  List<Product> _products = [];

  // ── State ───────────────────────────────────────────────────────────────────
  bool _isLoading = false;
  bool _isLoadingProducts = false;
  String? _error;

  // ── Getters ─────────────────────────────────────────────────────────────────
  List<AppBanner> get banners => _banners;
  List<Category> get categories => _categories;
  List<Product> get featuredProducts => _featuredProducts;
  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  bool get isLoadingProducts => _isLoadingProducts;
  String? get error => _error;

  // ── Public API ───────────────────────────────────────────────────────────────

  /// Load banners, categories, featured products, and normal products in one shot.
  Future<void> loadAll({
    String? categoryId,
    String? search,
    String sortBy = 'newest',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    await Future.wait([
      _fetchBanners(),
      _fetchCategories(),
      _fetchFeatured(),
      _fetchProducts(categoryId: categoryId, search: search, sortBy: sortBy),
    ]);

    _isLoading = false;
    notifyListeners();
  }

  /// Re-fetch products only (for search / filter / sort changes).
  Future<void> loadProducts({
    String? categoryId,
    String? search,
    String sortBy = 'newest',
  }) async {
    _isLoadingProducts = true;
    notifyListeners();

    await _fetchProducts(
      categoryId: categoryId,
      search: search,
      sortBy: sortBy,
    );

    _isLoadingProducts = false;
    notifyListeners();
  }

  // ── Private helpers ──────────────────────────────────────────────────────────

  Future<void> _fetchBanners() async {
    try {
      final res = await ApiService.get(ApiConstants.banners);
      _banners = ((res['data'] as List?) ?? [])
          .map((e) => AppBanner.fromJson(e))
          .toList();
    } catch (_) {
      _banners = [];
    }
  }

  Future<void> _fetchCategories() async {
    try {
      final res = await ApiService.get(ApiConstants.categories);
      _categories = ((res['data'] as List?) ?? [])
          .map((c) => Category.fromJson(c))
          .toList();
    } catch (_) {}
  }

  Future<void> _fetchFeatured() async {
    try {
      final res = await ApiService.get(
        ApiConstants.featuredProducts,
        queryParams: {'limit': '10'},
      );
      _featuredProducts = ((res['data'] as List?) ?? [])
          .map((p) => Product.fromJson(p))
          .toList();
    } catch (_) {
      _featuredProducts = [];
    }
  }

  Future<void> _fetchProducts({
    String? categoryId,
    String? search,
    String sortBy = 'newest',
  }) async {
    try {
      final params = <String, String>{
        'limit': '50',
        if (categoryId != null) 'categoryId': categoryId,
        if (search != null && search.isNotEmpty) 'search': search,
        if (sortBy != 'newest') 'sortBy': sortBy,
      };
      final res = await ApiService.get(ApiConstants.products, queryParams: params);
      final raw = res['data'];
      final list = raw is Map ? raw['products'] as List? : raw as List?;
      _products = (list ?? []).map((p) => Product.fromJson(p)).toList();
    } catch (_) {}
  }
}
