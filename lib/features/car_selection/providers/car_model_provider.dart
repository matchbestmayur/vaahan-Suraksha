import 'package:flutter/material.dart';
import '../../../core/models/car_brand.dart';
import '../../../core/services/car_service.dart';

class CarModelProvider extends ChangeNotifier {
  final CarService _svc = CarService();

  List<CarModel> _models = [];
  bool _loading = false;
  String? _error;

  List<CarModel> get models => _models;
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> loadModels(String brandId) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _models = await _svc.fetchModelsByBrand(brandId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
