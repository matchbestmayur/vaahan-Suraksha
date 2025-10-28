import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/models/subscription_plan.dart';
import '../../../core/services/api_client.dart';
import '../../../core/services/subscription_service.dart';
import '../../auth/controllers/auth_provider.dart';

class SubscriptionProvider extends ChangeNotifier {
  late final SubscriptionService _svc;

  SubscriptionProvider(AuthProvider auth) {
    _svc = SubscriptionService(ApiClient(http.Client(), auth));
  }

  List<SubscriptionPlan> _plans = [];
  bool _loading = false;
  String? _error;

  List<SubscriptionPlan> get plans => _plans;
  bool get isLoading => _loading;
  String? get error => _error;

  Future loadPlans() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _plans = await _svc.fetchPlans();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ✅ Subscribe to plan method
  Future<Map<String, dynamic>> subscribeToPlan({
    required String userId,
    required String planId,
    String? accessToken,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _svc.subscribeToPlan(
        userId: userId,
        planId: planId,
        accessToken: accessToken,
      );
      return res;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ✅ Cancel subscription method
  Future<bool> cancelSubscription({
    required String subscriptionId,
    String? accessToken,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _svc.cancelSubscription(
        subscriptionId: subscriptionId,
        accessToken: accessToken,
      );
      return res;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ✅ Fetch user subscriptions method
  Future<List<SubscriptionPlan>> fetchUserSubscriptions({
    required String userId,
    String? accessToken,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _svc.fetchUserSubscriptions(
        userId: userId,
        accessToken: accessToken,
      );
      return res;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ✅ Renew subscription method
  Future<Map<String, dynamic>> renewSubscription({
    required String subscriptionId,
    String? accessToken,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _svc.renewSubscription(
        subscriptionId: subscriptionId,
        accessToken: accessToken,
      );
      return res;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ✅ Change subscription plan method
  Future<Map<String, dynamic>> changeSubscriptionPlan({
    required String subscriptionId,
    required String newPlanId,
    String? accessToken,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _svc.changeSubscriptionPlan(
        subscriptionId: subscriptionId,
        newPlanId: newPlanId,
        accessToken: accessToken,
      );
      return res;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ✅ Get subscription usage method
  Future<Map<String, dynamic>> getSubscriptionUsage({
    required String subscriptionId,
    String? accessToken,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _svc.getSubscriptionUsage(
        subscriptionId: subscriptionId,
        accessToken: accessToken,
      );
      return res;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
