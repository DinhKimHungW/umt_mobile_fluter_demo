class ShopOrder {
  final String id;
  final double totalAmount;
  final String status;
  final String? qrCode;
  final String? paymentMethod;
  final DateTime createdAt;
  final List<ShopOrderItem> items;

  ShopOrder({
    required this.id,
    required this.totalAmount,
    required this.status,
    this.qrCode,
    this.paymentMethod,
    required this.createdAt,
    this.items = const [],
  });

  factory ShopOrder.fromJson(Map<String, dynamic> json) {
    return ShopOrder(
      id: json['id'],
      totalAmount: (json['totalAmount'] as num).toDouble(),
      status: json['status'],
      qrCode: json['qrCode'],
      paymentMethod: json['paymentMethod'],
      createdAt: DateTime.parse(json['createdAt']),
      items: json['items'] != null
          ? (json['items'] as List).map((i) => ShopOrderItem.fromJson(i)).toList()
          : [],
    );
  }
}

class ShopOrderItem {
  final String id;
  final String? variantId;
  final String? productId;
  final int quantity;
  final double price;
  final String? productName;
  final String? size;
  final String? color;
  final String? imageUrl;

  ShopOrderItem({
    required this.id,
    this.variantId,
    this.productId,
    required this.quantity,
    required this.price,
    this.productName,
    this.size,
    this.color,
    this.imageUrl,
  });

  String get displayName {
    String name = productName ?? 'Sản phẩm';
    final parts = [size, color].where((e) => e != null && e.isNotEmpty).toList();
    if (parts.isNotEmpty) name += ' (${parts.join(', ')})';
    return name;
  }

  factory ShopOrderItem.fromJson(Map<String, dynamic> json) {
    final variant = json['variant'] as Map<String, dynamic>?;
    final product = variant?['product'] as Map<String, dynamic>?;
    return ShopOrderItem(
      id: json['id'],
      variantId: json['variantId'] ?? variant?['id'],
      productId: variant?['productId'] ?? product?['id'],
      quantity: json['quantity'],
      price: (json['price'] as num).toDouble(),
      productName: product?['name'],
      size: variant?['size'],
      color: variant?['color'],
      imageUrl: product?['imageUrl'],
    );
  }
}

class CanteenOrder {
  final String id;
  final double totalAmount;
  final String status;
  final String? qrCode;
  final DateTime date;
  final DateTime createdAt;
  final List<CanteenOrderItem> items;
  final Map<String, dynamic>? pickupSlot;

  CanteenOrder({
    required this.id,
    required this.totalAmount,
    required this.status,
    this.qrCode,
    required this.date,
    required this.createdAt,
    this.items = const [],
    this.pickupSlot,
  });

  factory CanteenOrder.fromJson(Map<String, dynamic> json) {
    return CanteenOrder(
      id: json['id'],
      totalAmount: (json['totalAmount'] as num).toDouble(),
      status: json['status'],
      qrCode: json['qrCode'],
      date: DateTime.parse(json['date']),
      createdAt: DateTime.parse(json['createdAt']),
      items: json['items'] != null
          ? (json['items'] as List).map((i) => CanteenOrderItem.fromJson(i)).toList()
          : [],
      pickupSlot: json['pickupSlot'],
    );
  }
}

class CanteenOrderItem {
  final String id;
  final int quantity;
  final double price;
  final String? dishName;
  final Map<String, dynamic>? dish;

  CanteenOrderItem({
    required this.id,
    required this.quantity,
    required this.price,
    this.dishName,
    this.dish,
  });

  String get displayName => dishName ?? 'Món ăn';

  factory CanteenOrderItem.fromJson(Map<String, dynamic> json) {
    final dish = json['dish'] as Map<String, dynamic>?;
    return CanteenOrderItem(
      id: json['id'],
      quantity: json['quantity'],
      price: (json['price'] as num).toDouble(),
      dishName: dish?['name'],
      dish: dish,
    );
  }
}

// ─── REVIEW ─────────────────────────────────────────────

class Review {
  final String id;
  final String productId;
  final String orderId;
  final int rating;
  final String? comment;
  final DateTime createdAt;
  final String? productName;

  Review({
    required this.id,
    required this.productId,
    required this.orderId,
    required this.rating,
    this.comment,
    required this.createdAt,
    this.productName,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    final product = json['product'] as Map<String, dynamic>?;
    return Review(
      id: json['id'],
      productId: json['productId'],
      orderId: json['orderId'],
      rating: json['rating'],
      comment: json['comment'],
      createdAt: DateTime.parse(json['createdAt']),
      productName: product?['name'],
    );
  }
}
