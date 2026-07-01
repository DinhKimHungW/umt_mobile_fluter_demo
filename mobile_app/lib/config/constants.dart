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

  // Admin
  static const String adminUsers = '$baseUrl/admin/users';
  static String adminUserRole(String id) => '$baseUrl/admin/users/$id/role';
  static String adminUserStatus(String id) => '$baseUrl/admin/users/$id/status';

  static const String adminCategories = '$baseUrl/admin/categories';
  static String adminCategory(String id) => '$baseUrl/admin/categories/$id';

  static const String adminProducts = '$baseUrl/admin/products';
  static String adminProduct(String id) => '$baseUrl/admin/products/$id';
  static String adminProductRestock(String id) =>
      '$baseUrl/admin/products/$id/restock';

  static const String adminDishes = '$baseUrl/admin/dishes';
  static String adminDish(String id) => '$baseUrl/admin/dishes/$id';

  static const String adminMenu = '$baseUrl/admin/menu';
  static const String adminMenuWeek = '$baseUrl/admin/menu/week';
  static String adminMenuDay(String id) => '$baseUrl/admin/menu/$id';

  static const String adminOrders = '$baseUrl/admin/orders';
  static String adminOrderDetail(String type, String id) =>
      '$baseUrl/admin/orders/$type/$id';

  static const String adminBanners = '$baseUrl/admin/banners';
  static String adminBanner(String id) => '$baseUrl/admin/banners/$id';

  static const String adminConfig = '$baseUrl/admin/config';
  static String adminConfigKey(String key) => '$baseUrl/admin/config/$key';

  static const String adminReviews = '$baseUrl/admin/reviews';
  static String adminReview(String id) => '$baseUrl/admin/reviews/$id';

  static const String adminRevenueReport = '$baseUrl/admin/reports/revenue';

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
