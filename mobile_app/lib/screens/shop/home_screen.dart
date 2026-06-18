import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/product.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/common_widgets.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Local UI state only — data lives in ShopProvider
  bool _isSearching = false;
  String? _selectedCategory;
  String _sortBy = 'newest';
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  final _fmt = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
  Timer? _debounce;

  static const _sortOptions = {
    'newest': 'Mới nhất',
    'price_asc': 'Giá tăng dần',
    'price_desc': 'Giá giảm dần',
    'name': 'Tên A-Z',
  };

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.removeListener(_onSearchChanged);
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _loadProducts);
  }

  Future<void> _loadAll() async {
    await context.read<ShopProvider>().loadAll(
          categoryId: _selectedCategory,
          search: _searchCtrl.text.trim(),
          sortBy: _sortBy,
        );
    if (mounted) {
      setState(() {
        _isSearching = _searchCtrl.text.trim().isNotEmpty ||
            _selectedCategory != null ||
            _sortBy != 'newest';
      });
    }
  }

  Future<void> _loadProducts() async {
    await context.read<ShopProvider>().loadProducts(
          categoryId: _selectedCategory,
          search: _searchCtrl.text.trim(),
          sortBy: _sortBy,
        );
    if (mounted) {
      setState(() {
        _isSearching = _searchCtrl.text.trim().isNotEmpty ||
            _selectedCategory != null ||
            _sortBy != 'newest';
      });
    }
  }

  void _openFilterSheet() {
    String tempSort = _sortBy;
    String? tempCategory = _selectedCategory;
    final shop = context.read<ShopProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const BoldItalicText('Bộ lọc & Sắp xếp', fontSize: 20),
                  const SizedBox(height: 20),

                  // Sort section
                  const Text('Sắp xếp theo', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primary)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _sortOptions.entries.map((e) {
                      final selected = tempSort == e.key;
                      return ChoiceChip(
                        label: Text(e.value),
                        selected: selected,
                        onSelected: (_) => setSheetState(() => tempSort = e.key),
                        selectedColor: AppColors.secondary,
                        labelStyle: TextStyle(
                          color: selected ? AppColors.white : AppColors.primary,
                          fontWeight: FontWeight.w600, fontSize: 13,
                        ),
                        backgroundColor: AppColors.white,
                        side: BorderSide(color: selected ? AppColors.secondary : AppColors.primary),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Category section
                  const Text('Danh mục', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primary)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Tất cả'),
                        selected: tempCategory == null,
                        onSelected: (_) => setSheetState(() => tempCategory = null),
                        selectedColor: AppColors.secondary,
                        labelStyle: TextStyle(
                          color: tempCategory == null ? AppColors.white : AppColors.primary,
                          fontWeight: FontWeight.w600, fontSize: 13,
                        ),
                        backgroundColor: AppColors.white,
                        side: BorderSide(color: tempCategory == null ? AppColors.secondary : AppColors.primary),
                      ),
                      ...shop.categories.map((c) {
                        final selected = tempCategory == c.id;
                        return ChoiceChip(
                          label: Text(c.name),
                          selected: selected,
                          onSelected: (_) => setSheetState(() => tempCategory = c.id),
                          selectedColor: AppColors.secondary,
                          labelStyle: TextStyle(
                            color: selected ? AppColors.white : AppColors.primary,
                            fontWeight: FontWeight.w600, fontSize: 13,
                          ),
                          backgroundColor: AppColors.white,
                          side: BorderSide(color: selected ? AppColors.secondary : AppColors.primary),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setSheetState(() {
                              tempSort = 'newest';
                              tempCategory = null;
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.primary, width: 2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Đặt lại', style: TextStyle(fontWeight: FontWeight.w800, fontStyle: FontStyle.italic, color: AppColors.primary)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            setState(() {
                              _sortBy = tempSort;
                              _selectedCategory = tempCategory;
                            });
                            _loadProducts();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Áp dụng', style: TextStyle(fontWeight: FontWeight.w800, fontStyle: FontStyle.italic, color: AppColors.white)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _clearSearch() {
    _searchCtrl.clear();
    _searchFocus.unfocus();
    setState(() {
      _selectedCategory = null;
      _sortBy = 'newest';
      _isSearching = false;
    });
    _loadProducts();
  }

  int get _activeFilterCount {
    int count = 0;
    if (_selectedCategory != null) count++;
    if (_sortBy != 'newest') count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final products = shop.products;
    final featuredProducts = shop.featuredProducts;
    final categories = shop.categories;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const BoldItalicText('UMT Shop', fontSize: 22, color: AppColors.white),
        automaticallyImplyLeading: false,
      ),
      body: shop.isLoading && products.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAll,
              child: CustomScrollView(
                slivers: [
                  // Featured products section — only show when NOT searching/filtering
                  if (featuredProducts.isNotEmpty && !_isSearching)
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                            child: BoldItalicText('Sản phẩm nổi bật', fontSize: 20),
                          ),
                          SizedBox(
                            height: 220,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              itemCount: featuredProducts.length,
                              itemBuilder: (_, i) => _buildFeaturedCard(featuredProducts[i]),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Search + Filter
                  SliverToBoxAdapter(child: _buildSearchBar()),

                  // Category chips
                  SliverToBoxAdapter(child: _buildCategoryChips(categories)),

                  // Active filters info bar
                  if (_isSearching)
                    SliverToBoxAdapter(child: _buildActiveFiltersBar(categories)),

                  // Section title
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const BoldItalicText('Sản phẩm', fontSize: 20),
                          shop.isLoadingProducts
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(
                                  '${products.length} kết quả',
                                  style: const TextStyle(color: AppColors.textLight, fontSize: 13),
                                ),
                        ],
                      ),
                    ),
                  ),

                  // Product grid or empty state
                  if (products.isEmpty)
                    SliverToBoxAdapter(child: _buildEmptyState())
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      sliver: SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 0.72,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _buildProductCard(products[index]),
                          childCount: products.length,
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                ],
              ),
            ),
    );
  }

  Widget _buildFeaturedCard(Product product) {
    return SizedBox(
      width: 160,
      child: BorderedCard(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        padding: const EdgeInsets.all(8),
        onTap: () => _goToDetail(product),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ProductImage(imageUrl: product.imageUrl, width: double.infinity),
                  if (product.isOutOfStock || product.isExpired)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(100),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(4)),
                          child: Text(product.isExpired ? 'Hết hạn' : 'Hết hàng', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                  // Purchase count badge
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(200),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.shopping_bag, color: Colors.white, size: 12),
                          const SizedBox(width: 3),
                          Text(
                            'Đã bán ${product.totalSold}',
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Featured badge
                  Positioned(
                    top: 4,
                    left: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: AppColors.secondary, borderRadius: BorderRadius.circular(12)),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star, color: Colors.white, size: 10),
                          SizedBox(width: 2),
                          Text('Nổi bật', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 9)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, fontStyle: FontStyle.italic, color: AppColors.primary),
            ),
            const SizedBox(height: 2),
            BoldItalicText(_fmt.format(product.basePrice), fontSize: 12, color: AppColors.accent),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              focusNode: _searchFocus,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Tìm kiếm sản phẩm...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: _clearSearch,
                      )
                    : null,
                filled: true,
                fillColor: AppColors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Stack(
            children: [
              Container(
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
                child: IconButton(
                  icon: const Icon(Icons.tune, color: AppColors.white),
                  onPressed: _openFilterSheet,
                ),
              ),
              if (_activeFilterCount > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 18, height: 18,
                    decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(9)),
                    alignment: Alignment.center,
                    child: Text('$_activeFilterCount', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips(List<Category> categories) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _chip('Tất cả', _selectedCategory == null, () {
            setState(() => _selectedCategory = null);
            _loadProducts();
          }),
          ...categories.map((c) => _chip(c.name, _selectedCategory == c.id, () {
                setState(() => _selectedCategory = c.id);
                _loadProducts();
              })),
        ],
      ),
    );
  }

  Widget _buildActiveFiltersBar(List<Category> categories) {
    final parts = <String>[];
    if (_searchCtrl.text.trim().isNotEmpty) parts.add('"${_searchCtrl.text.trim()}"');
    if (_selectedCategory != null) {
      final cat = categories.where((c) => c.id == _selectedCategory).firstOrNull;
      if (cat != null) parts.add(cat.name);
    }
    if (_sortBy != 'newest') parts.add(_sortOptions[_sortBy] ?? '');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.filter_alt_outlined, size: 16, color: AppColors.secondary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              parts.join(' · '),
              style: const TextStyle(color: AppColors.secondary, fontSize: 12, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          GestureDetector(
            onTap: _clearSearch,
            child: const Text('Xóa bộ lọc', style: TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 32),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            'Không tìm thấy sản phẩm',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textLight),
          ),
          const SizedBox(height: 8),
          const Text(
            'Thử thay đổi từ khóa hoặc bộ lọc',
            style: TextStyle(fontSize: 13, color: AppColors.textLight),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: _clearSearch,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Xóa bộ lọc'),
            style: TextButton.styleFrom(foregroundColor: AppColors.secondary),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.secondary,
        labelStyle: TextStyle(color: selected ? AppColors.white : AppColors.primary, fontWeight: FontWeight.w600),
        backgroundColor: AppColors.white,
        side: const BorderSide(color: AppColors.primary),
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    final outOfStock = product.isOutOfStock;
    final expired = product.isExpired;
    return Opacity(
      opacity: (outOfStock || expired) ? 0.7 : 1.0,
      child: BorderedCard(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.all(8),
        onTap: () => _goToDetail(product),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ProductImage(imageUrl: product.imageUrl, width: double.infinity),
                  if (outOfStock || expired)
                    Positioned(
                      top: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(4)),
                        child: Text(expired ? 'Hết hạn' : 'Hết hàng', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, fontStyle: FontStyle.italic, color: AppColors.primary),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    _fmt.format(product.basePrice),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, fontStyle: FontStyle.italic, color: AppColors.accent),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(color: outOfStock ? AppColors.textLight : AppColors.accent, borderRadius: BorderRadius.circular(50)),
                  child: const Icon(Icons.shopping_basket, color: AppColors.white, size: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _goToDetail(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: product.id)),
    );
  }
}
