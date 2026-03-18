import 'product.dart';

class Cart {
  final String id;
  final List<CartItem> items;
  final double totalAmount;

  Cart({required this.id, this.items = const [], this.totalAmount = 0});

  factory Cart.fromJson(Map<String, dynamic> json) {
    return Cart(
      id: json['id'],
      items: json['items'] != null
          ? (json['items'] as List).map((i) => CartItem.fromJson(i)).toList()
          : [],
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
    );
  }
}

class CartItem {
  final String id;
  final String variantId;
  final int quantity;
  final ProductVariant? variant;
  final Product? product;

  CartItem({required this.id, required this.variantId, required this.quantity, this.variant, this.product});

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final variantJson = json['variant'];
    Product? product;
    ProductVariant? variant;

    if (variantJson != null) {
      variant = ProductVariant.fromJson(variantJson);
      if (variantJson['product'] != null) {
        product = Product.fromJson(variantJson['product']);
      }
    }

    return CartItem(
      id: json['id'],
      variantId: json['variantId'] ?? json['variant_id'] ?? '',
      quantity: json['quantity'],
      variant: variant,
      product: product,
    );
  }
}
