import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/services/api_client.dart';
import '../../../core/services/car_service.dart';
import '../../auth/controllers/auth_provider.dart';

class CarCreateProvider extends ChangeNotifier {
  late final CarService _svc;
  final AuthProvider auth;

  CarCreateProvider({required this.auth}) {
    _svc = CarService(ApiClient(http.Client(), auth));
  }

  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _lastResponse;

  bool get isLoading => _loading;
  String? get error => _error;
  Map<String, dynamic>? get lastResponse => _lastResponse;

  Future<Map<String, dynamic>> createCar({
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
      print('Creating car with brandId: $brandId, modelId: $carModelId');
      final res = await _svc.createCar(
        brandId: brandId,
        carModelId: carModelId,
        transmission: transmission,
        fuel: fuel,
      );
      _lastResponse = res;
      print('Car created successfully: $res');
      return res;
    } catch (e, stackTrace) {
      print('Error creating car: $e');
      print('Stack trace: $stackTrace');
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
