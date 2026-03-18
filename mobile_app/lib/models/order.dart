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
  final int quantity;
  final double price;

  ShopOrderItem({required this.id, required this.quantity, required this.price});

  factory ShopOrderItem.fromJson(Map<String, dynamic> json) {
    return ShopOrderItem(
      id: json['id'],
      quantity: json['quantity'],
      price: (json['price'] as num).toDouble(),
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
  final Map<String, dynamic>? dish;

  CanteenOrderItem({required this.id, required this.quantity, required this.price, this.dish});

  factory CanteenOrderItem.fromJson(Map<String, dynamic> json) {
    return CanteenOrderItem(
      id: json['id'],
      quantity: json['quantity'],
      price: (json['price'] as num).toDouble(),
      dish: json['dish'],
    );
  }
}
