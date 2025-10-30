import 'dart:convert';
import 'package:vaahansuraksha/core/models/plan_model.dart';

import '../constants/url.dart';
import '../models/service_model.dart';
import '../models/subscription_plan.dart';
import 'api_client.dart';

class ServiceService {
  final ApiClient _apiClient;

  ServiceService(this._apiClient);

  /// Fetch all services
  Future<List<ServiceModel>> fetchServices() async {
    final url = Uri.parse('$baseServerUrl/service/');

    final res = await _apiClient.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      final List data = decoded['data'] ?? [];
      return data.map((item) => ServiceModel.fromJson(item)).toList();
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to load services');
    }
  }

  /// Fetch subscription services
  Future<List<SubscriptionPlan>> fetchSubscriptionServices() async {
    final url = Uri.parse('$baseServerUrl/service/subscription/');

    final res = await _apiClient.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      final List data = decoded['data'] ?? [];
      return data.map((item) => SubscriptionPlan.fromJson(item)).toList();
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to load subscription services');
    }
  }

  /// Fetch one-time services
  Future<List<PlanModel>> fetchOneTimeServices() async {
    final url = Uri.parse('$baseServerUrl/oneTime/');

    final res = await _apiClient.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      final List data = decoded['data'] ?? [];
      return data.map((item) => PlanModel.fromJson(item)).toList();
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to load one-time services');
    }
  }

  /// Get service by ID
  Future<ServiceModel> fetchServiceById(String serviceId) async {
    final url = Uri.parse('$baseServerUrl/service/$serviceId');

    final res = await _apiClient.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      return ServiceModel.fromJson(decoded['data']);
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to load service details');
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
    final url = Uri.parse('$baseServerUrl/service/book');

    final body = jsonEncode({
      'userId': userId,
      'serviceId': serviceId,
      'bookingDate': bookingDate.toIso8601String(),
      if (notes != null) 'notes': notes,
      if (address != null) 'address': address,
    });

    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      final decoded = jsonDecode(res.body);
      return decoded;
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to book service');
    }
  }

  /// Cancel booking
  Future<bool> cancelBooking(String bookingId) async {
    final url = Uri.parse('$baseServerUrl/service/cancel/$bookingId');

    final res = await _apiClient.delete(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (res.statusCode == 200) {
      return true;
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to cancel booking');
    }
  }

  /// Fetch user booking history
  Future<List<Map<String, dynamic>>> fetchBookingHistory(String userId) async {
    final url = Uri.parse('$baseServerUrl/service/bookings/$userId');

    final res = await _apiClient.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      final List data = decoded['data'] ?? [];
      return data.cast<Map<String, dynamic>>();
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to fetch booking history');
    }
  }

  /// Get booking details by ID
  Future<Map<String, dynamic>> fetchBookingById(String bookingId) async {
    final url = Uri.parse('$baseServerUrl/service/booking/$bookingId');

    final res = await _apiClient.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      return decoded['data'];
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to fetch booking details');
    }
  }

  /// Rate a service
  Future<bool> rateService({
    required String bookingId,
    required double rating,
    String? review,
  }) async {
    final url = Uri.parse('$baseServerUrl/service/rate');

    final body = jsonEncode({
      'bookingId': bookingId,
      'rating': rating,
      if (review != null && review.isNotEmpty) 'review': review,
    });

    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      return true;
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to rate service');
    }
  }

  /// Get service availability
  Future<List<String>> getServiceAvailability({
    required String serviceId,
    required DateTime date,
  }) async {
    final url = Uri.parse('$baseServerUrl/service/availability/$serviceId');

    final body = jsonEncode({
      'date': date.toIso8601String().split('T')[0],
    });

    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      final List slots = decoded['data']['availableSlots'] ?? [];
      return slots.cast<String>();
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to fetch availability');
    }
  }

  /// Search services
  Future<List<ServiceModel>> searchServices({
    String? query,
    String? category,
  }) async {
    final url = Uri.parse('$baseServerUrl/service/search');

    final body = <String, dynamic>{};
    if (query != null && query.isNotEmpty) body['query'] = query;
    if (category != null && category.isNotEmpty) body['category'] = category;

    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      final List data = decoded['data'] ?? [];
      return data.map((item) => ServiceModel.fromJson(item)).toList();
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to search services');
    }
  }

  /// Subscribe to service
  Future<Map<String, dynamic>> subscribeToService({
    required String userId,
    required String subscriptionId,
    required String planDuration, // 'monthly', 'quarterly', 'yearly'
  }) async {
    final url = Uri.parse('$baseServerUrl/service/subscribe');

    final body = jsonEncode({
      'userId': userId,
      'subscriptionId': subscriptionId,
      'planDuration': planDuration,
    });

    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      final decoded = jsonDecode(res.body);
      return decoded;
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to subscribe');
    }
  }

  /// Cancel subscription
  Future<bool> cancelSubscription(String subscriptionId) async {
    final url = Uri.parse('$baseServerUrl/service/subscription/cancel/$subscriptionId');

    final res = await _apiClient.delete(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (res.statusCode == 200) {
      return true;
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to cancel subscription');
    }
  }

  /// Get user subscriptions
  Future<List<Map<String, dynamic>>> fetchUserSubscriptions(String userId) async {
    final url = Uri.parse('$baseServerUrl/service/subscriptions/$userId');

    final res = await _apiClient.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      final List data = decoded['data'] ?? [];
      return data.cast<Map<String, dynamic>>();
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to fetch subscriptions');
    }
  }
}
