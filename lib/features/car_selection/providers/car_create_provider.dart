import 'package:flutter/material.dart';
import '../../../core/services/car_service.dart';
import '../../auth/controllers/auth_provider.dart';

class CarCreateProvider extends ChangeNotifier {
  final CarService _svc = CarService();
  final AuthProvider auth;

  CarCreateProvider({required this.auth});

  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _lastResponse;

  bool get isLoading => _loading;
  String? get error => _error;
  Map<String, dynamic>? get lastResponse => _lastResponse;

  Future<void> createCar({
    required String brandId,
    required String carModelId,
    required String transmission,
    required String fuel,
  }) async {
    _loading = true;
    _error = null;
    _lastResponse = null;
    notifyListeners();

    try {
      final res = await _svc.createCar(
        brandId: brandId,
        carModelId: carModelId,
        transmission: transmission,
        fuel: fuel,
        accessToken: auth.accessToken, // attach if needed later
      );
      _lastResponse = res;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
