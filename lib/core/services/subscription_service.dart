import 'dart:convert';
import '../constants/url.dart';
import '../models/subscription_plan.dart';
import 'api_client.dart';

class SubscriptionService {
  final ApiClient _apiClient;

  SubscriptionService(this._apiClient);

  // Fetch all subscription plans
  Future<List<SubscriptionPlan>> fetchPlans() async {
    final url = Uri.parse('$baseServerUrl/plan/');
    final res = await _apiClient.get(url);

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final List list = decoded['data'] ?? [];
      return list.map((e) => SubscriptionPlan.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch plans: ${res.statusCode}');
    }
  }

  // Subscribe user to a plan
  Future<Map<String, dynamic>> subscribeToPlan({
    required String userId,
    required String planId,
    String? accessToken,
  }) async {
    final url = Uri.parse('$baseServerUrl/subscription/');
    final headers = {
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };

    final body = jsonEncode({
      'userId': userId,
      'planId': planId,
    });

    final res = await _apiClient.post(url, headers: headers, body: body);

    if (res.statusCode == 200 || res.statusCode == 201) {
      final data = jsonDecode(res.body);
      return data;
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to subscribe to plan');
    }
  }

  // Cancel active subscription
  Future<bool> cancelSubscription({
    required String subscriptionId,
    String? accessToken,
  }) async {
    final url = Uri.parse('$baseServerUrl/subscription/cancel/$subscriptionId/');
    final headers = {
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };

    final res = await _apiClient.delete(url, headers: headers);

    if (res.statusCode == 200) {
      return true;
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to cancel subscription');
    }
  }

  // Fetch user's active subscriptions
  Future<List<SubscriptionPlan>> fetchUserSubscriptions({
    required String userId,
    String? accessToken,
  }) async {
    final url = Uri.parse('$baseServerUrl/subscription/user/$userId/');
    final headers = {
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };

    final res = await _apiClient.get(url, headers: headers);

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final List list = decoded['data'] ?? [];
      return list.map((e) => SubscriptionPlan.fromJson(e)).toList();
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to fetch user subscriptions');
    }
  }

  // Renew expired subscription
  Future<Map<String, dynamic>> renewSubscription({
    required String subscriptionId,
    String? accessToken,
  }) async {
    final url = Uri.parse('$baseServerUrl/subscription/renew/$subscriptionId/');
    final headers = {
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };

    final res = await _apiClient.post(url, headers: headers);

    if (res.statusCode == 200 || res.statusCode == 201) {
      final data = jsonDecode(res.body);
      return data;
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to renew subscription');
    }
  }

  // Upgrade/Downgrade subscription plan
  Future<Map<String, dynamic>> changeSubscriptionPlan({
    required String subscriptionId,
    required String newPlanId,
    String? accessToken,
  }) async {
    final url = Uri.parse('$baseServerUrl/subscription/change-plan/');
    final headers = {
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };

    final body = jsonEncode({
      'subscriptionId': subscriptionId,
      'newPlanId': newPlanId,
    });

    final res = await _apiClient.put(url, headers: headers, body: body);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data;
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to change subscription plan');
    }
  }

  // Get subscription usage details
  Future<Map<String, dynamic>> getSubscriptionUsage({
    required String subscriptionId,
    String? accessToken,
  }) async {
    final url = Uri.parse('$baseServerUrl/subscription/usage/$subscriptionId/');
    final headers = {
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };

    final res = await _apiClient.get(url, headers: headers);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return data['data'] ?? {};
    } else {
      final error = jsonDecode(res.body);
      throw Exception(error['message'] ?? 'Failed to fetch subscription usage');
    }
  }
}
