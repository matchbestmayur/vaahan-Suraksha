import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/models/user_car.dart';
import '../../../core/services/api_client.dart';
import '../../../core/services/car_service.dart';
import '../../auth/controllers/auth_provider.dart';

class MyVehicleProvider extends ChangeNotifier {
  late final CarService _svc;
  final AuthProvider auth;

  MyVehicleProvider({required this.auth}) {
    _svc = CarService(ApiClient(http.Client(), auth));
  }

  List<UserCar> _cars = [];
  bool _loading = false;
  String? _error;

  List<UserCar> get cars => _cars;
  bool get isLoading => _loading;
  String? get error => _error;

  /// Load all user's cars
  Future<void> loadCars() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      print('Loading user cars...');
      _cars = await _svc.fetchUserCars();
      print('Loaded ${_cars.length} cars');
    } catch (e, stackTrace) {
      print('Error loading cars: $e');
      print('Stack trace: $stackTrace');
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Refresh cars list
  Future<void> refresh() => loadCars();

  /// Update car details
  Future<Map<String, dynamic>> updateCar({
    required String carId,
    String? brandId,
    String? carModelId,
    String? transmission,
    String? fuel,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      print('Updating car: $carId');
      final res = await _svc.updateCar(
        carId: carId,
        brandId: brandId,
        carModelId: carModelId,
        transmission: transmission,
        fuel: fuel,
      );
      print('Car updated successfully: $res');

      // Refresh cars after update
      await loadCars();

      return res;
    } catch (e, stackTrace) {
      print('Error updating car: $e');
      print('Stack trace: $stackTrace');
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Delete car
  Future<bool> deleteCar(String carId) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      print('Deleting car: $carId');
      final res = await _svc.deleteCar(carId: carId);
      print('Car deleted successfully');

      // Remove from local list immediately
      _cars.removeWhere((car) => car.id == carId);

      return res;
    } catch (e, stackTrace) {
      print('Error deleting car: $e');
      print('Stack trace: $stackTrace');
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Get specific car by ID
  UserCar? getCarById(String carId) {
    try {
      return _cars.firstWhere((car) => car.id == carId);
    } catch (e) {
      return null;
    }
  }
}
