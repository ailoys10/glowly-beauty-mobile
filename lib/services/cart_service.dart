// lib/services/cart_service.dart (FIXED - LENGKAP)
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import 'auth_service.dart';

class CartService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ════════════════════════════════════════════════════════
  // 🆕 ADD TO CART - SEND KE SERVER
  // ════════════════════════════════════════════════════════
  Future<Map<String, dynamic>> addToCart(int productId, int quantity) async {
    final headers = await _getHeaders();

    print("📦 ADD TO CART - Product: $productId, Qty: $quantity");

    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/cart'),
      headers: headers,
      body: jsonEncode({'product_id': productId, 'quantity': quantity}),
    );

    print("📦 ADD TO CART - Status: ${response.statusCode}");
    print("📦 ADD TO CART - Body: ${response.body}");

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Gagal add to cart: ${response.body}');
    }

    return jsonDecode(response.body);
  }

  // ════════════════════════════════════════════════════════
  // 🆕 FETCH CART - GET DARI SERVER
  // ════════════════════════════════════════════════════════
  Future<Map<String, dynamic>> fetchCart() async {
    final headers = await _getHeaders();

    print("📦 FETCH CART");

    final response = await http.get(
      Uri.parse('${AppConfig.baseUrl}/cart'),
      headers: headers,
    );

    print("📦 FETCH CART - Status: ${response.statusCode}");
    print("📦 FETCH CART - Body: ${response.body}");

    if (response.statusCode != 200) {
      throw Exception('Gagal fetch cart: ${response.body}');
    }

    final data = jsonDecode(response.body);
    return data['data'] ?? {};
  }

  // ════════════════════════════════════════════════════════
  // 🆕 UPDATE QUANTITY
  // ════════════════════════════════════════════════════════
  Future<Map<String, dynamic>> updateQuantity(
      int productId, int quantity) async {
    final headers = await _getHeaders();

    print("📦 UPDATE QTY - Product: $productId, Qty: $quantity");

    final response = await http.put(
      Uri.parse('${AppConfig.baseUrl}/cart/$productId'),
      headers: headers,
      body: jsonEncode({'quantity': quantity}),
    );

    print("📦 UPDATE QTY - Status: ${response.statusCode}");

    if (response.statusCode != 200) {
      throw Exception('Gagal update quantity: ${response.body}');
    }

    return jsonDecode(response.body);
  }

  // ════════════════════════════════════════════════════════
  // 🆕 REMOVE FROM CART
  // ════════════════════════════════════════════════════════
  Future<void> removeFromCart(int productId) async {
    final headers = await _getHeaders();

    print("📦 REMOVE - Product: $productId");

    final response = await http.delete(
      Uri.parse('${AppConfig.baseUrl}/cart/$productId'),
      headers: headers,
    );

    print("📦 REMOVE - Status: ${response.statusCode}");

    if (response.statusCode != 200) {
      throw Exception('Gagal remove from cart: ${response.body}');
    }
  }

  // ════════════════════════════════════════════════════════
  // 🆕 CLEAR CART
  // ════════════════════════════════════════════════════════
  Future<void> clearCart() async {
    final headers = await _getHeaders();

    print("📦 CLEAR CART");

    final response = await http.delete(
      Uri.parse('${AppConfig.baseUrl}/cart'),
      headers: headers,
    );

    print("📦 CLEAR CART - Status: ${response.statusCode}");

    if (response.statusCode != 200) {
      throw Exception('Gagal clear cart: ${response.body}');
    }
  }

  // ════════════════════════════════════════════════════════
  // CHECKOUT
  // ════════════════════════════════════════════════════════
  Future<void> checkoutSelected(List<int> cartItemIds) async {
    final headers = await _getHeaders();

    headers['Content-Type'] = 'application/json'; // 🔥 WAJIB

    print("🛒 CHECKOUT SELECTED - Items: $cartItemIds");
    print("🛒 CHECKOUT SELECTED - Count: ${cartItemIds.length}");

    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/cart/checkout'),
      headers: headers,
      body: jsonEncode({
        'cartItemIds': cartItemIds, // ✔ sesuai backend
      }),
    );

    print("🛒 CHECKOUT - Status: ${response.statusCode}");
    print("🛒 CHECKOUT - Body: ${response.body}");

    final data = jsonDecode(response.body);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(data['message'] ?? 'Checkout gagal');
    }

    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'Checkout gagal');
    }
  }
}
