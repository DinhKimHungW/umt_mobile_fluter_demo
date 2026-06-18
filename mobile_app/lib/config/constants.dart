class ApiConstants {
  static const String baseUrl = 'http://localhost:3000/api';

  // Auth
  static const String register = '$baseUrl/auth/register';
  static const String login = '$baseUrl/auth/login';
  static const String forgotPassword = '$baseUrl/auth/forgot-password';
  static const String resetPassword = '$baseUrl/auth/reset-password';
  static const String profile = '$baseUrl/users/profile';

  // Shop
  static const String banners = '$baseUrl/shop/banners';
  static const String categories = '$baseUrl/shop/categories';
  static const String products = '$baseUrl/shop/products';
  static const String featuredProducts = '$baseUrl/shop/products/featured';
  static String productDetail(String id) => '$baseUrl/shop/products/$id';

  // Cart
  static const String cart = '$baseUrl/cart';
  static String cartItem(String id) => '$baseUrl/cart/items/$id';
  static const String shopCheckout = '$baseUrl/shop/checkout';

  // Canteen
  static const String canteenMenu = '$baseUrl/canteen/menu';
  static const String canteenSlots = '$baseUrl/canteen/slots';
  static const String canteenOrders = '$baseUrl/canteen/orders';

  // Orders
  static const String myOrders = '$baseUrl/orders/me';
  static String cancelOrder(String id) => '$baseUrl/orders/$id/cancel';

  // Staff
  static const String staffMenu = '$baseUrl/staff/menu';
  static const String staffOrders = '$baseUrl/staff/orders';
  static String staffUpdateStatus(String type, String id) =>
      '$baseUrl/staff/orders/$type/$id/status';
  static const String staffScanQr = '$baseUrl/staff/orders/scan-qr';
  static String staffToggleSoldOut(String menuDayDishId) =>
      '$baseUrl/staff/menu/$menuDayDishId/sold-out';

  // Reviews
  static const String createReview = '$baseUrl/shop/reviews';
  static String productReviews(String productId) =>
      '$baseUrl/shop/products/$productId/reviews';
  static String orderReviews(String orderId) =>
      '$baseUrl/shop/orders/$orderId/reviews';

  /// Proxy external image URL through backend to avoid CORS
  static String imageProxy(String url) =>
      '$baseUrl/image-proxy?url=${Uri.encodeComponent(url)}';
}
