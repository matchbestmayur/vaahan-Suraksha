import 'package:flutter/material.dart';
import '../../../core/models/subscription_plan.dart';
import '../../../core/services/subscription_service.dart';

class SubscriptionProvider extends ChangeNotifier {
  final SubscriptionService _svc = SubscriptionService();

  List<SubscriptionPlan> _plans = [];
  bool _loading = false;
  String? _error;

  List<SubscriptionPlan> get plans => _plans;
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
}
