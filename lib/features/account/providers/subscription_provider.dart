import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/models/subscription_plan.dart';
import '../../../core/services/api_client.dart';
import '../../../core/services/subscription_service.dart';
import '../../auth/controllers/auth_provider.dart';

class SubscriptionProvider extends ChangeNotifier {
  late final SubscriptionService _svc;
  final AuthProvider _auth;

  SubscriptionProvider(this._auth) {
    _svc = SubscriptionService(ApiClient(http.Client(), _auth));
    loadUserSubscription();
  }

  List<SubscriptionPlan> _plans = [];
  SubscriptionPlan? _activeSubscription;
  bool _loading = false;
  String? _error;

  List<SubscriptionPlan> get plans => _plans;
  SubscriptionPlan? get activeSubscription => _activeSubscription;
  bool get hasActiveSubscription => _activeSubscription != null;
  List<String> get allowedServiceIds =>
      _activeSubscription?.services.map((s) => s.serviceId).toList() ?? [];

  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> loadPlans() async {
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

  Future<void> loadUserSubscription() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _activeSubscription = _auth.user?.currentPlan;
    } catch (e) {
      _error = e.toString();
      _activeSubscription = null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> setActiveSubscription(SubscriptionPlan subscription) async {
    _activeSubscription = subscription;
    notifyListeners();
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
