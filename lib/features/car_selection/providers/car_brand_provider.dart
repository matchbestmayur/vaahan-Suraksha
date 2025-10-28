import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/models/car_brand.dart';
import '../../../core/services/api_client.dart';
import '../../../core/services/car_service.dart';
import '../../auth/controllers/auth_provider.dart';

class CarBrandProvider extends ChangeNotifier {
  late final CarService _svc;

  List<CarBrand> _brands = [];
  bool _loading = false;
  String? _error;

  CarBrandProvider(AuthProvider auth) {
    _svc = CarService(ApiClient(http.Client(), auth));
  }

  List<CarBrand> get brands => _brands;
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> loadBrands() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      print('Loading brands...');
      _brands = await _svc.fetchBrands();
      print('Loaded ${_brands.length} brands');
    } catch (e, stackTrace) {
      print('Error loading brands: $e');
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
