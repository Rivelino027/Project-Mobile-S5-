import 'dart:convert';
import 'api_service.dart';

class CartItem {
  final int id;
  final int productId;
  final String name;
  final double price;
  final double promo;
  final double effectivePrice;
  final String images;
  final int quantity;
  final int stock;
  final double itemTotal;

  CartItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    required this.promo,
    required this.effectivePrice,
    required this.images,
    required this.quantity,
    required this.stock,
    required this.itemTotal,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] ?? 0,
      productId: json['product_id'] ?? 0,
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      promo: (json['promo'] ?? 0).toDouble(),
      effectivePrice:
          (json['effective_price'] ?? json['promo'] ?? json['price'] ?? 0)
              .toDouble(),
      images: json['images'] ?? '',
      quantity: json['quantity'] ?? 1,
      stock: json['stock'] ?? 0,
      itemTotal: (json['item_total'] ?? 0).toDouble(),
    );
  }
}

class CartResult {
  final bool success;
  final String message;
  final List<CartItem> items;
  final int totalItems;
  final double subtotal;

  CartResult({
    required this.success,
    required this.message,
    this.items = const [],
    this.totalItems = 0,
    this.subtotal = 0,
  });
}

class CartService {
  // Get cart items
  static Future<CartResult> getCart() async {
    try {
      final response = await ApiService.post('/cart.php', {
        'action': 'view',
      });

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final items = (data['items'] as List?)
                ?.map((item) => CartItem.fromJson(item))
                .toList() ??
            [];

        return CartResult(
          success: true,
          message: 'Cart loaded',
          items: items,
          totalItems: data['summary']?['total_items'] ?? 0,
          subtotal: (data['summary']?['subtotal'] ?? 0).toDouble(),
        );
      } else {
        return CartResult(
          success: false,
          message: data['message'] ?? 'Gagal memuat keranjang',
        );
      }
    } catch (e) {
      return CartResult(
        success: false,
        message: 'Network error: $e',
      );
    }
  }

  // Add to cart
  static Future<CartResult> addToCart(int productId, {int quantity = 1}) async {
    try {
      final response = await ApiService.post('/cart.php', {
        'action': 'add',
        'product_id': productId,
        'quantity': quantity,
      });

      final data = jsonDecode(response.body);

      return CartResult(
        success: data['success'] == true,
        message: data['message'] ??
            (data['success'] == true ? 'Ditambahkan ke keranjang' : 'Gagal'),
      );
    } catch (e) {
      return CartResult(
        success: false,
        message: 'Network error: $e',
      );
    }
  }

  // Update quantity
  static Future<CartResult> updateQuantity(int cartId, int quantity) async {
    try {
      final response = await ApiService.post('/cart.php', {
        'action': 'update',
        'cart_id': cartId,
        'quantity': quantity,
      });

      final data = jsonDecode(response.body);

      return CartResult(
        success: data['success'] == true,
        message: data['message'] ?? 'Updated',
      );
    } catch (e) {
      return CartResult(
        success: false,
        message: 'Network error: $e',
      );
    }
  }

  // Remove item
  static Future<CartResult> removeItem(int cartId) async {
    try {
      final response = await ApiService.post('/cart.php', {
        'action': 'delete',
        'cart_id': cartId,
      });

      final data = jsonDecode(response.body);

      return CartResult(
        success: data['success'] == true,
        message: data['message'] ?? 'Dihapus',
      );
    } catch (e) {
      return CartResult(
        success: false,
        message: 'Network error: $e',
      );
    }
  }

  // Clear cart
  static Future<CartResult> clearCart() async {
    try {
      final response = await ApiService.post('/cart.php', {
        'action': 'clear',
      });

      final data = jsonDecode(response.body);

      return CartResult(
        success: data['success'] == true,
        message: data['message'] ?? 'Keranjang dikosongkan',
      );
    } catch (e) {
      return CartResult(
        success: false,
        message: 'Network error: $e',
      );
    }
  }

  // Get cart count
  static Future<int> getCartCount() async {
    try {
      final response = await ApiService.post('/cart.php', {
        'action': 'count',
      });

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return data['count'] ?? 0;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }
}
