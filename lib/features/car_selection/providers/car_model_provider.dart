import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/models/car_brand.dart';
import '../../../core/services/api_client.dart';
import '../../../core/services/car_service.dart';
import '../../auth/controllers/auth_provider.dart';

class CarModelProvider extends ChangeNotifier {
  late final CarService _svc;

  List<CarModel> _models = [];
  bool _loading = false;
  String? _error;

  CarModelProvider(AuthProvider auth) {
    _svc = CarService(ApiClient(http.Client(), auth));
  }

  List<CarModel> get models => _models;
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> loadModels(String brandId) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      print('Loading models for brand: $brandId');
      _models = await _svc.fetchModelsByBrand(brandId);
      print('Loaded ${_models.length} models');
    } catch (e, stackTrace) {
      print('Error loading models: $e');
      print('Stack trace: $stackTrace');
      _error = e.toString();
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
