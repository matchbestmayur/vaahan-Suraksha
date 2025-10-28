import 'dart:convert';
import '../constants/url.dart';
import '../models/order_model.dart';
import 'api_client.dart';

class OrderService {
  final ApiClient _apiClient;

  OrderService(this._apiClient);

  /// Fetch user's order history (uses authenticated user from token)
  Future<List<Order>> fetchUserOrders() async {
    final url = Uri.parse('$baseServerUrl/order/my'); // FIXED: Changed endpoint

    print('[OrderService] Fetching orders for authenticated user');

    final res = await _apiClient.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    print('[OrderService] Orders response: ${res.statusCode}');
    print('[OrderService] Orders body: ${res.body}');

    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200) {
      final List ordersList = data['data'] ?? [];
      return ordersList.map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception(data['message'] ?? 'Failed to fetch orders');
    }
  }

  /// Fetch order by ID
  Future<Order> fetchOrderById(String orderId) async {
    final url = Uri.parse('$baseServerUrl/order/$orderId');

    print('[OrderService] Fetching order: $orderId');

    final res = await _apiClient.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    print('[OrderService] Order response: ${res.statusCode}');

    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200) {
      return Order.fromJson(data['data'] as Map<String, dynamic>);
    } else {
      throw Exception(data['message'] ?? 'Failed to fetch order');
    }
  }

  /// Cancel order
  Future<bool> cancelOrder(String orderId) async {
    final url = Uri.parse('$baseServerUrl/order/cancel/$orderId');

    print('[OrderService] Cancelling order: $orderId');

    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    print('[OrderService] Cancel response: ${res.statusCode}');

    if (res.statusCode == 200) {
      return true;
    } else {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      throw Exception(data['message'] ?? 'Failed to cancel order');
    }
  }

  /// Track order status
  Future<Map<String, dynamic>> trackOrder(String orderId) async {
    final url = Uri.parse('$baseServerUrl/order/track/$orderId');

    print('[OrderService] Tracking order: $orderId');

    final res = await _apiClient.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200) {
      return data['data'];
    } else {
      throw Exception(data['message'] ?? 'Failed to track order');
    }
  }
}
