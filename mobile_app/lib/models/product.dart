class Category {
  final String id;
  final String name;
  final String? description;

  Category({required this.id, required this.name, this.description});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(id: json['id'], name: json['name'], description: json['description']);
  }
}

class Product {
  final String id;
  final String name;
  final String? description;
  final double basePrice;
  final String? imageUrl;
  final bool isActive;
  final DateTime? expiryDate;
  final Category? category;
  final List<ProductVariant> variants;
  final int totalSold;
  final double averageRating;
  final int reviewCount;

  Product({
    required this.id,
    required this.name,
    this.description,
    required this.basePrice,
    this.imageUrl,
    this.isActive = true,
    this.expiryDate,
    this.category,
    this.variants = const [],
    this.totalSold = 0,
    this.averageRating = 0,
    this.reviewCount = 0,
  });

  /// Parse comma-separated imageUrl into a list of URLs
  List<String> get imageUrls {
    if (imageUrl == null || imageUrl!.trim().isEmpty) return [];
    return imageUrl!
        .split(',')
        .map((u) => u.trim())
        .where((u) => u.isNotEmpty)
        .toList();
  }

  /// Total stock across all variants
  int get totalStock => variants.fold(0, (sum, v) => sum + v.stockQuantity);

  bool get isOutOfStock => variants.isNotEmpty && totalStock <= 0;

  bool get isExpired => expiryDate != null && expiryDate!.isBefore(DateTime.now());

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      basePrice: (json['basePrice'] as num).toDouble(),
      imageUrl: json['imageUrl'],
      isActive: json['isActive'] ?? true,
      expiryDate: json['expiryDate'] != null ? DateTime.tryParse(json['expiryDate']) : null,
      category: json['category'] != null ? Category.fromJson(json['category']) : null,
      variants: json['variants'] != null
          ? (json['variants'] as List).map((v) => ProductVariant.fromJson(v)).toList()
          : [],
      totalSold: json['totalSold'] ?? 0,
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0,
      reviewCount: json['reviewCount'] ?? 0,
    );
  }
}

class ProductVariant {
  final String id;
  final String? size;
  final String? color;
  final double priceModifier;
  final int stockQuantity;

  ProductVariant({
    required this.id,
    this.size,
    this.color,
    this.priceModifier = 0,
    this.stockQuantity = 0,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: json['id'],
      size: json['size'],
      color: json['color'],
      priceModifier: (json['priceModifier'] as num?)?.toDouble() ?? 0,
      stockQuantity: json['stockQuantity'] ?? 0,
    );
  }

  double getPrice(double basePrice) => basePrice + priceModifier;
}
