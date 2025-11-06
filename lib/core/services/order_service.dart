import 'dart:convert';
import '../constants/url.dart';
import '../models/order_model.dart';
import 'api_client.dart';

class OrderService {
  final ApiClient _apiClient;

  OrderService(this._apiClient);

  Future<Map<String, dynamic>> createOneTimeOrder({
    required String name,
    required String phoneNo,
    required String scheduledOn,
    required String location,
    required String planId,
    required String pricingType,
    required String carType,
    required int amount,
    required List<String> serviceIds,
  }) async {
    final url = Uri.parse('$baseServerUrl/order/oneTime/create');
    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'phoneNo': phoneNo,
        'scheduledOn': scheduledOn,
        'location': location,
        'planId': planId,
        'pricingType': pricingType,
        'carType': carType,
        'amount': amount,
        'serviceIds': serviceIds,
      }),
    );

    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 201) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Failed to create order');
    }
  }

  Future<Map<String, dynamic>> verifyOneTimeOrder({
    required String razorpayPaymentId,
    required String razorpayOrderId,
    required String razorpaySignature,
    required String orderId,
  }) async {
    final url = Uri.parse('$baseServerUrl/order/oneTime/verify');
    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_order_id': razorpayOrderId,
        'razorpay_signature': razorpaySignature,
        'orderId': orderId,
      }),
    );

    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Failed to verify order');
    }
  }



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

  Future<Map<String, dynamic>> purchaseSubscription({
    required String planId,
    required int price,
    required int limit,
    required List<String> serviceIds,
  }) async {
    final url = Uri.parse('$baseServerUrl/service/subscription/b2c/purchase');
    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'planId': planId,
        'price': price,
        'limit': limit,
        'serviceIds': serviceIds,
      }),
    );

    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 201) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Failed to purchase subscription');
    }
  }

  Future<Map<String, dynamic>> verifySubscriptionOrder({
    required String razorpayPaymentId,
    required String razorpayOrderId,
    required String razorpaySignature,
    required String userId,
  }) async {
    final url = Uri.parse('$baseServerUrl/service/subscription/b2c/purchase/verify');
    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_order_id': razorpayOrderId,
        'razorpay_signature': razorpaySignature,
        'userId': userId,
      }),
    );

    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Failed to verify subscription');
    }
  }

  Future<Map<String, dynamic>> upgradeSubscription({
    required String planId,
    required int price,
    required int limit,
    required List<String> serviceIds,
  }) async {
    final url = Uri.parse('$baseServerUrl/service/subscription/upgrade');
    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'planId': planId,
        'price': price,
        'limit': limit,
        'serviceIds': serviceIds,
      }),
    );

    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Failed to upgrade subscription');
    }
  }

  Future<Map<String, dynamic>> verifyUpgradeSubscription({
    required String razorpayPaymentId,
    required String razorpayOrderId,
    required String razorpaySignature,
    required String userId,
  }) async {
    final url = Uri.parse('$baseServerUrl/service/subscription/upgrade/verify');
    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_order_id': razorpayOrderId,
        'razorpay_signature': razorpaySignature,
        'userId': userId,
      }),
    );

    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Failed to verify upgraded subscription');
    }
  }

  Future<Map<String, dynamic>> createMonthlyOrder({
    required String name,
    required String phoneNo,
    required String scheduledOn,
    required String location,
    required String planId,
    required List<String> serviceIds,
  }) async {
    final url = Uri.parse('$baseServerUrl/order/monthly/create');
    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'phoneNo': phoneNo,
        'scheduledOn': scheduledOn,
        'location': location,
        'planId': planId,
        'serviceIds': serviceIds,
      }),
    );

    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 201) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Failed to create monthly order');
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
