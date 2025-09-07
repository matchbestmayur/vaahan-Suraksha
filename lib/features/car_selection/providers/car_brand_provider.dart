import 'package:flutter/material.dart';
import '../../../core/models/car_brand.dart';
import '../../../core/services/car_service.dart';

class CarBrandProvider extends ChangeNotifier {
  final CarService _svc = CarService();

  List<CarBrand> _brands = [];
  bool _loading = false;
  String? _error;

  List<CarBrand> get brands => _brands;
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> loadBrands() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _brands = await _svc.fetchBrands();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
