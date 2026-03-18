import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../models/product.dart';
import '../../providers/cart_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Product? _product;
  ProductVariant? _selectedVariant;
  int _quantity = 1;
  bool _isLoading = true;
  int _currentImageIndex = 0;
  final _pageController = PageController();
  final _fmt = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  Future<void> _loadProduct() async {
    try {
      final res = await ApiService.get(ApiConstants.productDetail(widget.productId));
      setState(() {
        _product = Product.fromJson(res['data']);
        if (_product!.variants.isNotEmpty) _selectedVariant = _product!.variants.first;
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  double get _price {
    if (_product == null) return 0;
    return _product!.basePrice + (_selectedVariant?.priceModifier ?? 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildImageGallery() {
    final urls = _product!.imageUrls;
    if (urls.isEmpty) {
      return const ProductImage(imageUrl: null, height: 280, width: double.infinity, borderRadius: 0);
    }
    if (urls.length == 1) {
      return ProductImage(imageUrl: urls.first, height: 280, width: double.infinity, borderRadius: 0);
    }
    return Column(
      children: [
        SizedBox(
          height: 280,
          child: PageView.builder(
            controller: _pageController,
            itemCount: urls.length,
            onPageChanged: (i) => setState(() => _currentImageIndex = i),
            itemBuilder: (_, i) => ProductImage(
              imageUrl: urls[i],
              height: 280,
              width: double.infinity,
              borderRadius: 0,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(urls.length, (i) {
            return Container(
              width: _currentImageIndex == i ? 24 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: _currentImageIndex == i ? AppColors.primary : AppColors.textLight.withAlpha(100),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }

  Future<void> _addToCart() async {
    if (_selectedVariant == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn biến thể sản phẩm')),
      );
      return;
    }
    final cart = context.read<CartProvider>();
    final ok = await cart.addToCart(_selectedVariant!.id, _quantity);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? 'Đã thêm vào giỏ hàng' : 'Không đủ số lượng trong kho'),
          backgroundColor: ok ? AppColors.success : AppColors.accent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const BoldItalicText('Chi tiết sản phẩm', fontSize: 18, color: AppColors.white)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _product == null
              ? const Center(child: Text('Sản phẩm không tồn tại'))
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Image(s)
                      Stack(
                        children: [
                          _buildImageGallery(),
                          if (_product!.isOutOfStock || _product!.isExpired)
                            Positioned.fill(
                              child: Container(
                                color: Colors.black.withAlpha(100),
                                alignment: Alignment.center,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                  decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(12)),
                                  child: Text(_product!.isExpired ? 'HẾT HẠN' : 'HẾT HÀNG', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
                                ),
                              ),
                            ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BoldItalicText(_product!.name, fontSize: 22),
                            const SizedBox(height: 4),
                            if (_product!.category != null)
                              Text(_product!.category!.name, style: const TextStyle(color: AppColors.textLight)),
                            const SizedBox(height: 12),
                            BoldItalicText(_fmt.format(_price), fontSize: 20, color: AppColors.accent),
                            const SizedBox(height: 16),

                            // Description
                            if (_product!.description != null) ...[
                              const BoldItalicText('Mô tả', fontSize: 16),
                              const SizedBox(height: 4),
                              Text(_product!.description!, style: const TextStyle(fontSize: 14, height: 1.5)),
                              const SizedBox(height: 16),
                            ],

                            // Variants & Stock
                            if (_product!.variants.isNotEmpty) ...[
                              const BoldItalicText('Biến thể', fontSize: 16),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _product!.variants.map((v) {
                                  final isSelected = _selectedVariant?.id == v.id;
                                  final label = [v.size, v.color].where((s) => s != null && s.isNotEmpty).join(' - ');
                                  final displayName = label.isNotEmpty ? label : 'Mặc định';
                                  final outOfStock = v.stockQuantity <= 0;
                                  return ChoiceChip(
                                    label: Text(
                                      '$displayName (SL: ${v.stockQuantity})${outOfStock ? " - Hết" : ""}',
                                    ),
                                    selected: isSelected,
                                    onSelected: outOfStock ? null : (_) => setState(() => _selectedVariant = v),
                                    selectedColor: AppColors.primary,
                                    labelStyle: TextStyle(
                                      color: isSelected ? AppColors.white : (outOfStock ? AppColors.textLight : AppColors.primary),
                                      fontWeight: FontWeight.w600,
                                    ),
                                    backgroundColor: outOfStock ? AppColors.background : AppColors.white,
                                    side: BorderSide(color: outOfStock ? AppColors.textLight : AppColors.primary),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 8),
                              if (_selectedVariant != null)
                                Text(
                                  'Kho: ${_selectedVariant!.stockQuantity}',
                                  style: TextStyle(
                                    color: _selectedVariant!.stockQuantity > 0 ? AppColors.success : AppColors.accent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              const SizedBox(height: 16),
                            ],

                            // Quantity
                            Row(
                              children: [
                                const BoldItalicText('Số lượng', fontSize: 16),
                                const Spacer(),
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.primary, width: 2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove),
                                        onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        child: BoldItalicText('$_quantity', fontSize: 18),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.add),
                                        onPressed: () => setState(() => _quantity++),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
      bottomNavigationBar: _product != null
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: (_product!.isOutOfStock || _product!.isExpired)
                    ? PillButton(
                        text: _product!.isExpired ? 'HẾT HẠN' : 'HẾT HÀNG',
                        onPressed: () {},
                        backgroundColor: AppColors.textLight,
                        width: double.infinity,
                      )
                    : PillButton(
                        text: 'Thêm vào giỏ - ${_fmt.format(_price * _quantity)}',
                        onPressed: _addToCart,
                        backgroundColor: AppColors.accent,
                        width: double.infinity,
                      ),
              ),
            )
          : null,
    );
  }
}
