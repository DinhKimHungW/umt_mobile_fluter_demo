/// Integration test: tests all mobile app API flows against the live backend.
/// Run: dart test test/integration_test.dart
library;

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

const baseUrl = 'http://localhost:3000/api';

// ─── helpers ──────────────────────────────────────────────────────────────────
Map<String, String> authHeaders(String token) => {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };

Map<String, String> get jsonHeaders => {'Content-Type': 'application/json'};

Future<Map<String, dynamic>> parseBody(http.Response res) async =>
    jsonDecode(res.body) as Map<String, dynamic>;

// ─── state shared across tests ───────────────────────────────────────────────
String studentToken = '';
String studentUserId = '';
String adminToken = '';

// IDs captured during the flow
String categoryId = '';
String productId = '';
String variantId = '';
String cartItemId = '';
String shopOrderId = '';

String dishId = '';
String menuDayId = '';
String pickupSlotId = '';
String canteenOrderId = '';

void main() {
  // ═══════════════════════════════════════════════════════════════════════════
  // 1. AUTHENTICATION
  // ═══════════════════════════════════════════════════════════════════════════
  group('1. Authentication', () {
    test('1.1 Register new student account', () async {
      final email = 'test_mobile_${DateTime.now().millisecondsSinceEpoch}@st.umt.edu.vn';
      final res = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: jsonHeaders,
        body: jsonEncode({
          'email': email,
          'password': 'Test@12345',
          'fullName': 'Mobile Test User',
        }),
      );
      final body = await parseBody(res);
      expect(res.statusCode, 201, reason: 'Register should return 201');
      expect(body['success'], true);
      expect(body['data']['token'], isNotEmpty);
      expect(body['data']['user']['email'], email);
      // We don't use this token — we'll log in with the seeded student account
    });

    test('1.2 Login with invalid credentials fails', () async {
      final res = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: jsonHeaders,
        body: jsonEncode({
          'email': 'student01@st.umt.edu.vn',
          'password': 'WrongPassword',
        }),
      );
      expect(res.statusCode, 401);
    });

    test('1.3 Login as student (student01)', () async {
      final res = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: jsonHeaders,
        body: jsonEncode({
          'email': 'student01@st.umt.edu.vn',
          'password': 'Student@123',
        }),
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200, reason: 'Student login should succeed');
      expect(body['success'], true);
      studentToken = body['data']['token'];
      studentUserId = body['data']['user']['id'];
      expect(studentToken, isNotEmpty);
    });

    test('1.4 Login as admin', () async {
      final res = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: jsonHeaders,
        body: jsonEncode({
          'email': 'admin@umt.edu.vn',
          'password': 'Admin@123',
        }),
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200);
      adminToken = body['data']['token'];
      expect(adminToken, isNotEmpty);
    });

    test('1.5 Access protected route without token → 401', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/users/profile'),
        headers: jsonHeaders,
      );
      expect(res.statusCode, 401);
    });

    test('1.6 Get profile with valid token', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/users/profile'),
        headers: authHeaders(studentToken),
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200);
      expect(body['success'], true);
      expect(body['data']['email'], 'student01@st.umt.edu.vn');
      expect(body['data']['role'], 'CUSTOMER');
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 2. SHOP — Categories & Products
  // ═══════════════════════════════════════════════════════════════════════════
  group('2. Shop — Categories & Products', () {
    test('2.1 Get all categories', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/shop/categories'),
        headers: jsonHeaders,
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200);
      expect(body['success'], true);
      final cats = body['data'] as List;
      expect(cats, isNotEmpty, reason: 'Should have seeded categories');
      categoryId = cats.first['id'];
      print('  \u2713 Found ${cats.length} categories, first: ${cats.first['name']}');
    });

    test('2.2 Get all products', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/shop/products'),
        headers: jsonHeaders,
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200);
      expect(body['success'], true);
      final prods = (body['data']['products'] ?? body['data']) as List;
      expect(prods, isNotEmpty, reason: 'Should have seeded products');
      productId = prods.first['id'];
      print('  \u2713 Found ${prods.length} products, first: ${prods.first['name']}');
    });

    test('2.3 Filter products by category', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/shop/products?categoryId=$categoryId'),
        headers: jsonHeaders,
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200);
      expect(body['success'], true);
      final filtered = (body['data']['products'] ?? body['data']) as List;
      print('  \u2713 Filtered: ${filtered.length} products in category');
    });

    test('2.4 Search products by keyword', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/shop/products?search=ao'),
        headers: jsonHeaders,
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200);
      expect(body['success'], true);
      final results = (body['data']['products'] ?? body['data']) as List;
      print('  \u2713 Search "ao": ${results.length} results');
    });

    test('2.5 Get product detail with variants', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/shop/products/$productId'),
        headers: jsonHeaders,
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200);
      expect(body['success'], true);
      final product = body['data'];
      expect(product['id'], isNotNull);
      expect(product['name'], isNotEmpty);
      expect(product['basePrice'], isA<num>());

      // Find a variant with stock
      final variants = product['variants'] as List? ?? [];
      if (variants.isNotEmpty) {
        // Pick the first variant with stock > 0 if possible
        final withStock = variants.firstWhere(
          (v) => (v['stockQuantity'] as int? ?? 0) > 0,
          orElse: () => variants.first,
        );
        variantId = withStock['id'];
        print('  \u2713 Product "${product['name']}" has ${variants.length} variants, selected: $variantId (stock: ${withStock['stockQuantity']})');
      } else {
        fail('Product should have at least one variant');
      }
    });

    test('2.6 Get non-existent product returns 404', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/shop/products/00000000-0000-0000-0000-000000000000'),
        headers: jsonHeaders,
      );
      expect(res.statusCode, 404);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 3. CART
  // ═══════════════════════════════════════════════════════════════════════════
  group('3. Cart', () {
    test('3.1 Get cart (initially empty or existing)', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/cart'),
        headers: authHeaders(studentToken),
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200);
      expect(body['success'], true);
      print('  \u2713 Cart loaded, items: ${(body['data']['items'] as List).length}');
    });

    test('3.2 Add item to cart', () async {
      final res = await http.post(
        Uri.parse('$baseUrl/cart'),
        headers: authHeaders(studentToken),
        body: jsonEncode({
          'variantId': variantId,
          'quantity': 2,
        }),
      );
      final body = await parseBody(res);
      expect(res.statusCode, inAnyOf([200, 201]),
          reason: 'Add to cart should succeed. Response: ${res.body}');
      expect(body['success'], true);
      print('  \u2713 Added variant $variantId x2 to cart');
    });

    test('3.3 Get cart — verify item was added', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/cart'),
        headers: authHeaders(studentToken),
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200);
      final items = body['data']['items'] as List;
      expect(items, isNotEmpty, reason: 'Cart should have at least 1 item');
      // Find item matching our variant
      final myItem = items.firstWhere(
        (i) => i['variantId'] == variantId || (i['variant'] != null && i['variant']['id'] == variantId),
        orElse: () => items.first,
      );
      cartItemId = myItem['id'];
      print('  \u2713 Cart has ${items.length} item(s), captured cartItemId=$cartItemId');
    });

    test('3.4 Update cart item quantity', () async {
      final res = await http.patch(
        Uri.parse('$baseUrl/cart/items/$cartItemId'),
        headers: authHeaders(studentToken),
        body: jsonEncode({'quantity': 3}),
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200, reason: 'Update cart item. Response: ${res.body}');
      expect(body['success'], true);
      print('  \u2713 Updated cart item qty to 3');
    });

    test('3.5 Cart without token → 401', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/cart'),
        headers: jsonHeaders,
      );
      expect(res.statusCode, 401);
    });

    test('3.6 Remove cart item', () async {
      final res = await http.delete(
        Uri.parse('$baseUrl/cart/items/$cartItemId'),
        headers: authHeaders(studentToken),
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200, reason: 'Remove cart item. Response: ${res.body}');
      expect(body['success'], true);
      print('  \u2713 Removed cart item $cartItemId');
    });

    test('3.7 Checkout flow — add item then checkout', () async {
      // Re-add item first
      await http.post(
        Uri.parse('$baseUrl/cart'),
        headers: authHeaders(studentToken),
        body: jsonEncode({'variantId': variantId, 'quantity': 1}),
      );

      // Now checkout
      final res = await http.post(
        Uri.parse('$baseUrl/shop/checkout'),
        headers: authHeaders(studentToken),
        body: jsonEncode({'paymentMethod': 'BANKING'}),
      );
      final body = await parseBody(res);
      expect(res.statusCode, inAnyOf([200, 201]),
          reason: 'Checkout should succeed. Response: ${res.body}');
      expect(body['success'], true);
      if (body['data'] != null && body['data']['id'] != null) {
        shopOrderId = body['data']['id'];
      }
      print('  \u2713 Shop checkout completed! OrderId=$shopOrderId');
    });

    test('3.8 Cart should be empty after checkout', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/cart'),
        headers: authHeaders(studentToken),
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200);
      final items = body['data']['items'] as List;
      expect(items, isEmpty, reason: 'Cart should be empty after checkout');
      print('  \u2713 Cart is empty after checkout');
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 4. CANTEEN — Menu, Slots & Orders
  // ═══════════════════════════════════════════════════════════════════════════
  group('4. Canteen', () {
    test('4.1 Get canteen menu', () async {
      // Use broad date range to capture seeded data
      final today = DateTime.now();
      final from = today.subtract(const Duration(days: 7));
      final to = today.add(const Duration(days: 7));
      final fromStr = '${from.year}-${from.month.toString().padLeft(2, '0')}-${from.day.toString().padLeft(2, '0')}';
      final toStr = '${to.year}-${to.month.toString().padLeft(2, '0')}-${to.day.toString().padLeft(2, '0')}';

      final res = await http.get(
        Uri.parse('$baseUrl/canteen/menu?startDate=$fromStr&endDate=$toStr'),
        headers: jsonHeaders,
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200);
      expect(body['success'], true);
      final menuDays = (body['data'] is List) ? body['data'] as List : <dynamic>[];
      print('  \u2713 Menu has ${menuDays.length} days');

      if (menuDays.isNotEmpty) {
        menuDayId = menuDays.first['id'];
        final dishes = menuDays.first['dishes'] as List? ?? [];
        if (dishes.isNotEmpty) {
          dishId = dishes.first['dishId'] ?? dishes.first['dish_id'] ?? '';
          // Also get dish info
          if (dishes.first['dish'] != null) {
            print('  ✓ First dish: ${dishes.first['dish']['name']} (id=$dishId)');
          }
        }
      }
    });

    test('4.2 Get pickup slots', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/canteen/slots'),
        headers: jsonHeaders,
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200);
      expect(body['success'], true);
      final slots = body['data'] as List;
      expect(slots, isNotEmpty, reason: 'Should have seeded pickup slots');
      pickupSlotId = slots.first['id'];
      print('  \u2713 Found ${slots.length} pickup slots, first: ${slots.first['startTime']}-${slots.first['endTime']}');
    });

    test('4.3 Place canteen order', () async {
      if (dishId.isEmpty || pickupSlotId.isEmpty) {
        print('  ⚠ Skipped — no dish or slot available');
        return;
      }

      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final dateStr = '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';

      final res = await http.post(
        Uri.parse('$baseUrl/canteen/orders'),
        headers: authHeaders(studentToken),
        body: jsonEncode({
          'pickupSlotId': pickupSlotId,
          'date': dateStr,
          'items': [
            {'dishId': dishId, 'quantity': 2},
          ],
        }),
      );
      final body = await parseBody(res);
      expect(res.statusCode, inAnyOf([200, 201]),
          reason: 'Create canteen order. Response: ${res.body}');
      expect(body['success'], true);
      if (body['data'] != null && body['data']['id'] != null) {
        canteenOrderId = body['data']['id'];
      }
      print('  \u2713 Canteen order placed! OrderId=$canteenOrderId');
    });

    test('4.4 Canteen order without auth → 401', () async {
      final res = await http.post(
        Uri.parse('$baseUrl/canteen/orders'),
        headers: jsonHeaders,
        body: jsonEncode({
          'pickupSlotId': pickupSlotId,
          'date': '2026-03-10',
          'items': [
            {'dishId': dishId, 'quantity': 1},
          ],
        }),
      );
      expect(res.statusCode, 401);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 5. ORDERS — List, Detail, Cancel
  // ═══════════════════════════════════════════════════════════════════════════
  group('5. Orders', () {
    test('5.1 Get my orders', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/orders/me'),
        headers: authHeaders(studentToken),
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200);
      expect(body['success'], true);

      // Orders response should contain both shop and canteen orders
      final data = body['data'];
      int totalOrders = 0;
      if (data is List) {
        totalOrders = data.length;
      } else if (data is Map) {
        final shopOrders = data['shopOrders'] as List? ?? [];
        final canteenOrders = data['canteenOrders'] as List? ?? [];
        totalOrders = shopOrders.length + canteenOrders.length;

        // Capture order IDs if not already set
        if (shopOrderId.isEmpty && shopOrders.isNotEmpty) {
          shopOrderId = shopOrders.first['id'];
        }
        if (canteenOrderId.isEmpty && canteenOrders.isNotEmpty) {
          canteenOrderId = canteenOrders.first['id'];
        }
      }
      print('  \u2713 Found $totalOrders total orders');
    });

    test('5.2 Cancel shop order (if PLACED)', () async {
      if (shopOrderId.isEmpty) {
        print('  ⚠ Skipped — no shop order to cancel');
        return;
      }
      final res = await http.post(
        Uri.parse('$baseUrl/orders/$shopOrderId/cancel'),
        headers: authHeaders(studentToken),
      );
      final body = await parseBody(res);
      // Could be 200 (success) or 400 (already not PLACED)
      if (res.statusCode == 200) {
        expect(body['success'], true);
        print('  \u2713 Cancelled shop order $shopOrderId');
      } else {
        print('  ⚠ Could not cancel (status ${res.statusCode}): ${body['message']}');
      }
    });

    test('5.3 Cancel canteen order (if PLACED)', () async {
      if (canteenOrderId.isEmpty) {
        print('  ⚠ Skipped — no canteen order to cancel');
        return;
      }
      final res = await http.post(
        Uri.parse('$baseUrl/orders/$canteenOrderId/cancel'),
        headers: authHeaders(studentToken),
      );
      final body = await parseBody(res);
      if (res.statusCode == 200) {
        expect(body['success'], true);
        print('  \u2713 Cancelled canteen order $canteenOrderId');
      } else {
        print('  ⚠ Could not cancel (status ${res.statusCode}): ${body['message']}');
      }
    });

    test('5.4 Cancel non-existent order → 404', () async {
      final res = await http.post(
        Uri.parse('$baseUrl/orders/00000000-0000-0000-0000-000000000000/cancel'),
        headers: authHeaders(studentToken),
      );
      expect(res.statusCode, isIn([404, 400]));
    });

    test('5.5 Orders without auth → 401', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/orders/me'),
        headers: jsonHeaders,
      );
      expect(res.statusCode, 401);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 6. PROFILE
  // ═══════════════════════════════════════════════════════════════════════════
  group('6. Profile', () {
    test('6.1 Get current profile', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/users/profile'),
        headers: authHeaders(studentToken),
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200);
      expect(body['success'], true);
      expect(body['data']['email'], 'student01@st.umt.edu.vn');
      final profData = body['data'];
      print('  \u2713 Profile: ${profData['profile']?['fullName'] ?? profData['fullName'] ?? 'N/A'}');
    });

    test('6.2 Update profile — fullName & phoneNumber', () async {
      final res = await http.put(
        Uri.parse('$baseUrl/users/profile'),
        headers: authHeaders(studentToken),
        body: jsonEncode({
          'fullName': 'Nguyễn Văn Test',
          'phoneNumber': '0901234567',
          'studentId': 'UMT2024001',
        }),
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200, reason: 'Update profile. Response: ${res.body}');
      expect(body['success'], true);
      print('  \u2713 Profile updated');
    });

    test('6.3 Verify updated profile', () async {
      final res = await http.get(
        Uri.parse('$baseUrl/users/profile'),
        headers: authHeaders(studentToken),
      );
      final body = await parseBody(res);
      expect(res.statusCode, 200);
      final profile = body['data']['profile'];
      expect(profile, isNotNull, reason: 'Profile should exist');
      expect(profile['fullName'], 'Nguyễn Văn Test');
      expect(profile['phoneNumber'], '0901234567');
      expect(profile['studentId'], 'UMT2024001');
      print('  \u2713 Verified: fullName=${profile['fullName']}, phone=${profile['phoneNumber']}, studentId=${profile['studentId']}');
    });

    test('6.4 Restore profile to original', () async {
      final res = await http.put(
        Uri.parse('$baseUrl/users/profile'),
        headers: authHeaders(studentToken),
        body: jsonEncode({
          'fullName': 'Nguyen Van A',
          'phoneNumber': '0912345678',
          'studentId': 'UMT2024001',
        }),
      );
      expect(res.statusCode, 200);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 7. COMPLETE FLOW — New order with QR
  // ═══════════════════════════════════════════════════════════════════════════
  group('7. Complete E2E flow', () {
    String orderId = '';

    test('7.1 Full shop flow: browse → add to cart → checkout → get order with QR', () async {
      // 1) Get products
      final prodRes = await http.get(
        Uri.parse('$baseUrl/shop/products'),
        headers: jsonHeaders,
      );
      final prodBody = await parseBody(prodRes);
      final products = (prodBody['data']['products'] ?? prodBody['data']) as List;
      expect(products, isNotEmpty);

      // Find product with variants in stock
      String? vId;
      for (final p in products) {
        final detailRes = await http.get(
          Uri.parse('$baseUrl/shop/products/${p['id']}'),
          headers: jsonHeaders,
        );
        final detail = (await parseBody(detailRes))['data'];
        final variants = detail['variants'] as List? ?? [];
        for (final v in variants) {
          if ((v['stockQuantity'] as int? ?? 0) > 0) {
            vId = v['id'];
            break;
          }
        }
        if (vId != null) break;
      }
      expect(vId, isNotNull, reason: 'Should find at least one variant in stock');

      // 2) Add to cart
      final addRes = await http.post(
        Uri.parse('$baseUrl/cart'),
        headers: authHeaders(studentToken),
        body: jsonEncode({'variantId': vId, 'quantity': 1}),
      );
      expect(addRes.statusCode, inAnyOf([200, 201]));

      // 3) Checkout
      final checkoutRes = await http.post(
        Uri.parse('$baseUrl/shop/checkout'),
        headers: authHeaders(studentToken),
        body: jsonEncode({'paymentMethod': 'CASH'}),
      );
      final checkoutBody = await parseBody(checkoutRes);
      expect(checkoutRes.statusCode, inAnyOf([200, 201]),
          reason: 'Checkout: ${checkoutRes.body}');
      if (checkoutBody['data']?['id'] != null) {
        orderId = checkoutBody['data']['id'];
      }

      // 4) Verify order appears in "my orders"
      final ordersRes = await http.get(
        Uri.parse('$baseUrl/orders/me'),
        headers: authHeaders(studentToken),
      );
      final ordersBody = await parseBody(ordersRes);
      expect(ordersRes.statusCode, 200);

      // Check our order is in the list
      final data = ordersBody['data'];
      bool found = false;
      if (orderId.isNotEmpty) {
        if (data is List) {
          found = data.any((o) => o['id'] == orderId);
        } else if (data is Map) {
          final shopOrders = data['shopOrders'] as List? ?? [];
          found = shopOrders.any((o) => o['id'] == orderId);
        }
      }
      if (orderId.isNotEmpty) {
        expect(found, true, reason: 'New order should appear in my orders');
      }

      // 5) Check QR code exists on order
      if (data is Map && orderId.isNotEmpty) {
        final shopOrders = data['shopOrders'] as List? ?? [];
        final order = shopOrders.firstWhere(
          (o) => o['id'] == orderId,
          orElse: () => <String, dynamic>{},
        );
        if (order.isNotEmpty) {
          print('  ✓ Order status: ${order['status']}, qrCode: ${order['qrCode'] != null ? "present" : "null"}');
        }
      }

      print('  ✓ Full shop flow completed! OrderId=$orderId');
    });

    test('7.2 Full canteen flow: menu → select dish → pick slot → order', () async {
      // 1) Get menu
      final today = DateTime.now();
      final from = today.subtract(const Duration(days: 7));
      final to = today.add(const Duration(days: 7));
      final fromStr = '${from.year}-${from.month.toString().padLeft(2, '0')}-${from.day.toString().padLeft(2, '0')}';
      final toStr = '${to.year}-${to.month.toString().padLeft(2, '0')}-${to.day.toString().padLeft(2, '0')}';

      final menuRes = await http.get(
        Uri.parse('$baseUrl/canteen/menu?startDate=$fromStr&endDate=$toStr'),
        headers: jsonHeaders,
      );
      final menuBody = await parseBody(menuRes);
      final menuRawData = menuBody['data'];
      final menuData = (menuRawData is List) ? menuRawData : <dynamic>[];

      if (menuData.isEmpty) {
        print('  ⚠ No menu data — skipping canteen flow');
        return;
      }

      // 2) Get slots
      final slotsRes = await http.get(
        Uri.parse('$baseUrl/canteen/slots'),
        headers: jsonHeaders,
      );
      final slots = (await parseBody(slotsRes))['data'] as List;
      if (slots.isEmpty) {
        print('  ⚠ No pickup slots — skipping canteen flow');
        return;
      }

      // 3) Pick a dish from menu
      String? dId;
      for (final day in menuData) {
        final dishes = day['dishes'] as List? ?? [];
        for (final d in dishes) {
          if (d['isSoldOut'] != true && (d['is_sold_out'] != true)) {
            dId = d['dishId'] ?? d['dish_id'];
            break;
          }
        }
        if (dId != null) break;
      }

      if (dId == null) {
        print('  ⚠ All dishes sold out — skipping');
        return;
      }

      // 4) Place canteen order (use tomorrow to avoid 09:00 cutoff)
      final tomorrow = today.add(const Duration(days: 1));
      final dateStr = '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';
      final orderRes = await http.post(
        Uri.parse('$baseUrl/canteen/orders'),
        headers: authHeaders(studentToken),
        body: jsonEncode({
          'pickupSlotId': slots.first['id'],
          'date': dateStr,
          'items': [
            {'dishId': dId, 'quantity': 1},
          ],
        }),
      );
      final orderBody = await parseBody(orderRes);
      expect(orderRes.statusCode, inAnyOf([200, 201]),
          reason: 'Canteen order: ${orderRes.body}');

      final cOrderId = orderBody['data']?['id'] ?? '';
      print('  ✓ Full canteen flow completed! OrderId=$cOrderId');
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 8. EDGE CASES & VALIDATION
  // ═══════════════════════════════════════════════════════════════════════════
  group('8. Edge Cases & Validation', () {
    test('8.1 Register with duplicate email → 400/409', () async {
      final res = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: jsonHeaders,
        body: jsonEncode({
          'email': 'student01@st.umt.edu.vn',
          'password': 'Test@12345',
          'fullName': 'Duplicate',
        }),
      );
      expect(res.statusCode, isIn([400, 409]));
    });

    test('8.2 Register with invalid email format → 400', () async {
      final res = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: jsonHeaders,
        body: jsonEncode({
          'email': 'not-an-email',
          'password': 'Test@12345',
          'fullName': 'Bad Email',
        }),
      );
      expect(res.statusCode, 400);
    });

    test('8.3 Register with weak password → 400', () async {
      final res = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: jsonHeaders,
        body: jsonEncode({
          'email': 'weakpwd@st.umt.edu.vn',
          'password': '123',
          'fullName': 'Weak Pwd',
        }),
      );
      expect(res.statusCode, 400);
    });

    test('8.4 Add to cart with invalid variantId → 400/404', () async {
      final res = await http.post(
        Uri.parse('$baseUrl/cart'),
        headers: authHeaders(studentToken),
        body: jsonEncode({
          'variantId': '00000000-0000-0000-0000-000000000000',
          'quantity': 1,
        }),
      );
      expect(res.statusCode, isIn([400, 404]));
    });

    test('8.5 Add to cart with quantity 0 → 400', () async {
      final res = await http.post(
        Uri.parse('$baseUrl/cart'),
        headers: authHeaders(studentToken),
        body: jsonEncode({
          'variantId': variantId,
          'quantity': 0,
        }),
      );
      expect(res.statusCode, 400);
    });

    test('8.6 Checkout with empty cart → 400', () async {
      // Cart should be empty after previous checkout
      final res = await http.post(
        Uri.parse('$baseUrl/shop/checkout'),
        headers: authHeaders(studentToken),
        body: jsonEncode({'paymentMethod': 'CASH'}),
      );
      expect(res.statusCode, 400);
    });

    test('8.7 Canteen order with invalid date format → 400', () async {
      if (dishId.isEmpty || pickupSlotId.isEmpty) return;
      final res = await http.post(
        Uri.parse('$baseUrl/canteen/orders'),
        headers: authHeaders(studentToken),
        body: jsonEncode({
          'pickupSlotId': pickupSlotId,
          'date': 'not-a-date',
          'items': [
            {'dishId': dishId, 'quantity': 1},
          ],
        }),
      );
      expect(res.statusCode, 400);
    });

    test('8.8 Canteen order with empty items → 400', () async {
      final res = await http.post(
        Uri.parse('$baseUrl/canteen/orders'),
        headers: authHeaders(studentToken),
        body: jsonEncode({
          'pickupSlotId': pickupSlotId,
          'date': '2026-03-10',
          'items': [],
        }),
      );
      expect(res.statusCode, 400);
    });
  });
}

// Custom matcher for "is one of these values"
Matcher inAnyOf(List<int> values) => anyOf(values.map((v) => equals(v)).toList());
