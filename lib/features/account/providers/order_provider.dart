import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/models/order_model.dart';
import '../../../core/services/api_client.dart';
import '../../../core/services/order_service.dart';
import '../../auth/controllers/auth_provider.dart';

class OrderProvider extends ChangeNotifier {
  late final OrderService _orderService;
  final AuthProvider auth;

  OrderProvider({required this.auth}) {
    _orderService = OrderService(ApiClient(http.Client(), auth));
  }

  List<Order> _orders = [];
  Order? _selectedOrder;
  bool _isLoading = false;
  String? _errorMessage;

  List<Order> get orders => _orders;
  Order? get selectedOrder => _selectedOrder;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<String> createOneTimeOrder({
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
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _orderService.createOneTimeOrder(
        name: name,
        phoneNo: phoneNo,
        scheduledOn: scheduledOn,
        location: location,
        planId: planId,
        pricingType: pricingType,
        carType: carType,
        amount: amount,
        serviceIds: serviceIds,
      );
      await loadUserOrders();
      final newOrderId = response['data']?['newOrderId'] as String?;
      if (newOrderId == null) {
        throw Exception('Failed to get new order ID');
      }
      return newOrderId;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> verifyOneTimeOrder({
    required String razorpayPaymentId,
    required String razorpayOrderId,
    required String razorpaySignature,
    required String orderId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _orderService.verifyOneTimeOrder(
        razorpayPaymentId: razorpayPaymentId,
        razorpayOrderId: razorpayOrderId,
        razorpaySignature: razorpaySignature,
        orderId: orderId,
      );
      await loadUserOrders();
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  /// Load user's order history (no userId needed, uses token)
  Future<void> loadUserOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      print('[OrderProvider] Loading orders for authenticated user');
      _orders = await _orderService.fetchUserOrders();
      print('[OrderProvider] Loaded ${_orders.length} orders');
    } catch (e, stackTrace) {
      print('[OrderProvider] Error loading orders: $e');
      print('[OrderProvider] Stack trace: $stackTrace');
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load specific order by ID
  Future<void> fetchOrderById(String orderId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      print('[OrderProvider] Loading order: $orderId');
      _selectedOrder = await _orderService.fetchOrderById(orderId);
      print('[OrderProvider] Order loaded successfully');
    } catch (e, stackTrace) {
      print('[OrderProvider] Error loading order: $e');
      print('[OrderProvider] Stack trace: $stackTrace');
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Cancel order
  Future<void> cancelOrder(String orderId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _orderService.cancelOrder(orderId);

      // Update local list
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _orders[index] = Order.fromJson({
          ..._orders[index].toJson(),
          'status': 'cancelled',
        });
      }

      // Update selected order if it's the same
      if (_selectedOrder?.id == orderId) {
        _selectedOrder = Order.fromJson({
          ..._selectedOrder!.toJson(),
          'status': 'cancelled',
        });
      }
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear selected order
  void clearSelectedOrder() {
    _selectedOrder = null;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Refresh orders
  Future<void> refresh() => loadUserOrders();

  Future<Map<String, dynamic>> purchaseSubscription({
    required String planId,
    required int price,
    required int limit,
    required List<String> serviceIds,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _orderService.purchaseSubscription(
        planId: planId,
        price: price,
        limit: limit,
        serviceIds: serviceIds,
      );
      return response;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> verifySubscriptionOrder({
    required String razorpayPaymentId,
    required String razorpayOrderId,
    required String razorpaySignature,
    required String userId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _orderService.verifySubscriptionOrder(
        razorpayPaymentId: razorpayPaymentId,
        razorpayOrderId: razorpayOrderId,
        razorpaySignature: razorpaySignature,
        userId: userId,
      );
      return response;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> upgradeSubscription({
    required String planId,
    required int price,
    required int limit,
    required List<String> serviceIds,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _orderService.upgradeSubscription(
        planId: planId,
        price: price,
        limit: limit,
        serviceIds: serviceIds,
      );
      return response;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> verifyUpgradeSubscription({
    required String razorpayPaymentId,
    required String razorpayOrderId,
    required String razorpaySignature,
    required String userId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _orderService.verifyUpgradeSubscription(
        razorpayPaymentId: razorpayPaymentId,
        razorpayOrderId: razorpayOrderId,
        razorpaySignature: razorpaySignature,
        userId: userId,
      );
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createMonthlyOrder({
    required String name,
    required String phoneNo,
    required String scheduledOn,
    required String location,
    required String planId,
    required List<String> serviceIds,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _orderService.createMonthlyOrder(
        name: name,
        phoneNo: phoneNo,
        scheduledOn: scheduledOn,
        location: location,
        planId: planId,
        serviceIds: serviceIds,
      );
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

}
