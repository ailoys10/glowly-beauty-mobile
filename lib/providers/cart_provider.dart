import 'package:flutter/foundation.dart';
import '../models/cart_model.dart';
import '../models/product_model.dart';
import '../services/cart_service.dart';

class CartProvider extends ChangeNotifier {
  final CartService _cartService = CartService();
  final List<CartItem> _items = [];
  bool _isLoading = false;
  // Getters
  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);
  bool get isEmpty => _items.isEmpty;
  bool get isLoading => _isLoading;
  double get totalPrice => _items.fold(0, (sum, i) => sum + i.totalPrice);

  String get formattedTotal {
    final f = totalPrice.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
    );
    return 'Rp $f';
  }

  // --- API Interaction Methods ---

  Future<void> fetchCartFromServer() async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _cartService.fetchCart();
      _items.clear();

      if (data['items'] != null && (data['items'] as List).isNotEmpty) {
        for (var itemData in data['items']) {
          try {
            final product = Product(
              id: itemData['product_id'],
              name: itemData['name'] ?? 'Unknown',
              price: (itemData['price'] as num).toDouble(),
              description: itemData['description'] ?? '',
              stock: itemData['stock'] ?? 0,
              category: itemData['category'] ?? '',
              imageUrl: itemData['image_url'] ?? '',
              rating: (itemData['rating'] as num?)?.toDouble() ?? 0.0,
            );
            _items.add(
              CartItem(
                id: itemData['cart_item_id'] ?? itemData['id'],
                product: product,
                quantity: itemData['quantity'] ?? 1,
              ),
            );
          } catch (e) {
            debugPrint("Error parsing cart item: $e");
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching cart: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addToCart(Product product, int quantity) async {
    try {
      await _cartService.addToCart(product.id, quantity);
      await fetchCartFromServer();
    } catch (e) {
      debugPrint("Add to cart error: $e");
      throw Exception('Gagal menambahkan ke keranjang');
    }
  }

  Future<void> decreaseQuantity(int productId) async {
    try {
      final idx = _items.indexWhere((i) => i.product.id == productId);
      if (idx >= 0) {
        final newQty = _items[idx].quantity - 1;
        if (newQty <= 0) {
          await removeItemById(_items[idx].id);
        } else {
          await _cartService.updateQuantity(productId, newQty);
        }
        await fetchCartFromServer();
      }
    } catch (e) {
      debugPrint("Decrease quantity error: $e");
      throw Exception('Gagal mengurangi jumlah');
    }
  }

  Future<void> increaseQuantity(int productId) async {
    try {
      final idx = _items.indexWhere((i) => i.product.id == productId);
      if (idx >= 0) {
        final product = _items[idx].product;
        final newQty = _items[idx].quantity + 1;

        if (newQty > product.stock) throw Exception('Stok tidak cukup');

        await _cartService.updateQuantity(productId, newQty);
        await fetchCartFromServer();
      }
    } catch (e) {
      debugPrint("Increase quantity error: $e");
      throw Exception('Gagal menambah jumlah');
    }
  }
  Future<void> removeItemById(int cartItemId) async {
    try {
      await _cartService.removeFromCart(cartItemId);
      await fetchCartFromServer();
    } catch (e) {
      debugPrint("Remove item error: $e");
      throw Exception('Gagal menghapus item');
    }
  }
  Future<void> removeItem(int productId) async {
    try {
      await _cartService.removeFromCart(productId);
      await fetchCartFromServer();
    } catch (e) {
      debugPrint("Remove item error: $e");
      throw Exception('Gagal menghapus item');
    }
  }

  Future<void> checkout(List<int> cartItemIds) async {
    try {
      await _cartService.checkoutSelected(cartItemIds);
      await fetchCartFromServer();
    } catch (e) {
      debugPrint("Checkout error: $e");
      throw Exception('Checkout gagal');
    }
  }

  // --- Helper Methods ---
  bool isInCart(int productId) => _items.any((i) => i.product.id == productId);
  int getQuantity(int productId) {
    final idx = _items.indexWhere((i) => i.product.id == productId);
    return idx >= 0 ? _items[idx].quantity : 0;
  }
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}