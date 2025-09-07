import 'package:flutter/material.dart';
import '../../../core/models/user_car.dart';
import '../../../core/services/car_service.dart';
import '../../auth/controllers/auth_provider.dart';

class MyVehicleProvider extends ChangeNotifier {
  final CarService _svc = CarService();
  final AuthProvider auth;

  MyVehicleProvider({required this.auth});

  List<UserCar> _cars = [];
  bool _loading = false;
  String? _error;

  List<UserCar> get cars => _cars;
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> loadCars() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _cars = await _svc.fetchUserCars(accessToken: auth.accessToken);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadCars();
}
