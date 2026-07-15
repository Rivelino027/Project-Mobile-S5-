import 'dart:convert';
import 'api_service.dart';

class CheckoutResult {
  final bool success;
  final String message;
  final String? orderId;
  final String? invoiceUrl;
  final double? totalAmount;

  CheckoutResult({
    required this.success,
    required this.message,
    this.orderId,
    this.invoiceUrl,
    this.totalAmount,
  });
}

class Order {
  final int id;
  final String orderId;
  final double totalAmount;
  final String status;
  final String? paymentStatus;
  final String? invoiceUrl;
  final String? paidAt;
  final String createdAt;
  final List<OrderItem>? items;

  Order({
    required this.id,
    required this.orderId,
    required this.totalAmount,
    required this.status,
    this.paymentStatus,
    this.invoiceUrl,
    this.paidAt,
    required this.createdAt,
    this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    List<OrderItem>? items;
    if (json['items'] != null) {
      items = (json['items'] as List)
          .map((item) => OrderItem.fromJson(item))
          .toList();
    }

    return Order(
      id: json['id'] ?? 0,
      orderId: json['order_id'] ?? '',
      totalAmount: (json['total_amount'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      paymentStatus: json['payment_status'],
      invoiceUrl: json['invoice_url'],
      paidAt: json['paid_at'],
      createdAt: json['created_at'] ?? '',
      items: items,
    );
  }

  String get statusDisplay {
    switch (status) {
      case 'paid':
        return 'Lunas';
      case 'pending':
        return 'Menunggu Pembayaran';
      case 'expired':
        return 'Kadaluarsa';
      case 'failed':
        return 'Gagal';
      default:
        return status;
    }
  }
}

class OrderItem {
  final String name;
  final int quantity;
  final double price;
  final String images;
  final double subtotal;

  OrderItem({
    required this.name,
    required this.quantity,
    required this.price,
    required this.images,
    required this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      name: json['name'] ?? '',
      quantity: json['quantity'] ?? 1,
      price: (json['price'] ?? 0).toDouble(),
      images: json['images'] ?? '',
      subtotal: (json['subtotal'] ?? 0).toDouble(),
    );
  }
}

class OrderService {
  // Checkout - create order and get Xendit invoice
  static Future<CheckoutResult> checkout() async {
    try {
      final response = await ApiService.post('/checkout.php', {});

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return CheckoutResult(
          success: true,
          message: data['message'] ?? 'Order berhasil dibuat',
          orderId: data['order_id'],
          invoiceUrl: data['invoice_url'],
          totalAmount: (data['total_amount'] ?? 0).toDouble(),
        );
      } else {
        return CheckoutResult(
          success: false,
          message: data['message'] ?? 'Gagal membuat order',
        );
      }
    } catch (e) {
      return CheckoutResult(
        success: false,
        message: 'Network error: $e',
      );
    }
  }

  // Get all orders
  static Future<List<Order>> getOrders() async {
    try {
      final response = await ApiService.post('/orders.php', {
        'action': 'list',
      });

      final data = jsonDecode(response.body);

      if (data['success'] == true && data['orders'] != null) {
        return (data['orders'] as List)
            .map((order) => Order.fromJson(order))
            .toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Get order detail
  static Future<Order?> getOrderDetail(String orderId) async {
    try {
      final response = await ApiService.post('/orders.php', {
        'action': 'detail',
        'order_id': orderId,
      });

      final data = jsonDecode(response.body);

      if (data['success'] == true && data['order'] != null) {
        return Order.fromJson(data['order']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Check order status
  static Future<String?> getOrderStatus(String orderId) async {
    try {
      final response = await ApiService.post('/orders.php', {
        'action': 'status',
        'order_id': orderId,
      });

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return data['status'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
