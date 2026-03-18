import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../models/product.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Product> _products = [];
  List<Category> _categories = [];
  bool _isLoading = true;
  String? _selectedCategory;
  final _searchCtrl = TextEditingController();
  final _fmt = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final catRes = await ApiService.get(ApiConstants.categories);
      _categories = (catRes['data'] as List).map((c) => Category.fromJson(c)).toList();

      await _loadProducts();
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  Future<void> _loadProducts() async {
    final params = <String, String>{
      'limit': '20',
      if (_selectedCategory != null) 'categoryId': _selectedCategory!,
      if (_searchCtrl.text.isNotEmpty) 'search': _searchCtrl.text,
    };
    final res = await ApiService.get(ApiConstants.products, queryParams: params);
    setState(() {
      _products = (res['data']['products'] as List).map((p) => Product.fromJson(p)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const BoldItalicText('UMT Shop', fontSize: 22, color: AppColors.white),
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: CustomScrollView(
                slivers: [
                  // Hero featured product
                  if (_products.isNotEmpty)
                    SliverToBoxAdapter(
                      child: _buildHeroCard(_products.first),
                    ),
                  // Search + Filter
                  SliverToBoxAdapter(child: _buildSearchBar()),
                  // Category chips
                  SliverToBoxAdapter(child: _buildCategoryChips()),
                  // Section title
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: BoldItalicText('Product', fontSize: 20),
                    ),
                  ),
                  // Product grid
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
                        (context, index) => _buildProductCard(_products[index]),
                        childCount: _products.length,
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                ],
              ),
            ),
    );
  }

  Widget _buildHeroCard(Product product) {
    return BorderedCard(
      margin: const EdgeInsets.all(16),
      borderWidth: 3,
      onTap: () => _goToDetail(product),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ProductImage(imageUrl: product.imageUrl, height: 180, width: double.infinity),
              if (product.isOutOfStock || product.isExpired)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(100),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(8)),
                      child: Text(product.isExpired ? 'HẾT HẠN' : 'HẾT HÀNG', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          BoldItalicText(product.name, fontSize: 18),
          const SizedBox(height: 4),
          Text(product.description ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BoldItalicText(_fmt.format(product.basePrice), fontSize: 16, color: AppColors.primary),
              Row(
                children: [
                  TextButton(
                    onPressed: () => _goToDetail(product),
                    child: const Text('More...', style: TextStyle(color: AppColors.secondary)),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(50)),
                    child: IconButton(
                      icon: const Icon(Icons.shopping_basket, color: AppColors.white, size: 20),
                      onPressed: () => _goToDetail(product),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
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
              onSubmitted: (_) => _loadProducts(),
              decoration: InputDecoration(
                hintText: 'Tìm kiếm sản phẩm...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppColors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
            child: IconButton(
              icon: const Icon(Icons.filter_list, color: AppColors.white),
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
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
          ..._categories.map((c) => _chip(c.name, _selectedCategory == c.id, () {
                setState(() => _selectedCategory = c.id);
                _loadProducts();
              })),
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
