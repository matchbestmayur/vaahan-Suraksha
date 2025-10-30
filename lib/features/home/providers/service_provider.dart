import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:vaahansuraksha/core/models/plan_model.dart';
import '../../../core/models/service_model.dart';
import '../../../core/models/subscription_plan.dart';
import '../../../core/services/api_client.dart';
import '../../../core/services/service_service.dart';
import '../../auth/controllers/auth_provider.dart';

class ServiceProvider extends ChangeNotifier {
  late final ServiceService _serviceService;

  ServiceProvider(AuthProvider auth) {
    _serviceService = ServiceService(ApiClient(http.Client(), auth));
  }

  // State variables
  List<ServiceModel> _services = [];
  List<SubscriptionPlan> _subscriptionServices = [];
  List<PlanModel> _oneTimeServices = [];
  ServiceModel? _serviceDetail;
  List<Map<String, dynamic>> _bookingHistory = [];
  List<String> _availableSlots = [];

  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<ServiceModel> get services => _services;
  List<SubscriptionPlan> get subscriptionServices => _subscriptionServices;
  List<PlanModel> get oneTimeServices => _oneTimeServices;
  ServiceModel? get serviceDetail => _serviceDetail;
  List<Map<String, dynamic>> get bookingHistory => _bookingHistory;
  List<String> get availableSlots => _availableSlots;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Load all services
  Future<void> loadServices() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _services = await _serviceService.fetchServices();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load subscription services
  Future<void> loadSubscriptionServices() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _subscriptionServices = await _serviceService.fetchSubscriptionServices();
      print('✅ Plans loaded: ${subscriptionServices.length}');
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load one-time services
  Future<void> loadOneTimeServices() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _oneTimeServices = await _serviceService.fetchOneTimeServices();
      print('✅ Plans loaded: ${_oneTimeServices.length}');
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch service detail by ID
  Future<void> fetchServiceDetail(String serviceId) async {
    _isLoading = true;
    _errorMessage = null;
    _serviceDetail = null;
    notifyListeners();

    try {
      _serviceDetail = await _serviceService.fetchServiceById(serviceId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Book a service
  Future<Map<String, dynamic>> bookService({
    required String userId,
    required String serviceId,
    required DateTime bookingDate,
    String? notes,
    String? address,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _serviceService.bookService(
        userId: userId,
        serviceId: serviceId,
        bookingDate: bookingDate,
        notes: notes,
        address: address,
      );
      return result;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Cancel booking
  Future<void> cancelBooking(String bookingId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _serviceService.cancelBooking(bookingId);
      // Refresh booking history after cancellation
      if (_bookingHistory.isNotEmpty) {
        _bookingHistory.removeWhere((booking) => booking['_id'] == bookingId);
      }
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load booking history
  Future<void> loadBookingHistory(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bookingHistory = await _serviceService.fetchBookingHistory(userId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Rate a service
  Future<void> rateService({
    required String bookingId,
    required double rating,
    String? review,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _serviceService.rateService(
        bookingId: bookingId,
        rating: rating,
        review: review,
      );
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get service availability
  Future<void> getServiceAvailability({
    required String serviceId,
    required DateTime date,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _availableSlots = await _serviceService.getServiceAvailability(
        serviceId: serviceId,
        date: date,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search services
  Future<List<ServiceModel>> searchServices({
    String? query,
    String? category,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await _serviceService.searchServices(
        query: query,
        category: category,
      );
      return results;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Subscribe to service
  Future<Map<String, dynamic>> subscribeToService({
    required String userId,
    required String subscriptionId,
    required String planDuration,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _serviceService.subscribeToService(
        userId: userId,
        subscriptionId: subscriptionId,
        planDuration: planDuration,
      );
      return result;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Cancel subscription
  Future<void> cancelSubscription(String subscriptionId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _serviceService.cancelSubscription(subscriptionId);
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear service detail
  void clearServiceDetail() {
    _serviceDetail = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
