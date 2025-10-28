import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/url.dart';
import '../models/car_brand.dart';
import '../models/user_car.dart';
import 'api_client.dart';

class CarService {
  final ApiClient _apiClient;

  CarService(this._apiClient);

  /// Fetch all car brands
  Future<List<CarBrand>> fetchBrands() async {
    final url = Uri.parse('$baseServerUrl/car/brand/');

    final res = await _apiClient.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    print('Brands Response Status: ${res.statusCode}');
    print('Brands Response Body: ${res.body}');

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final List list = decoded['data'] ?? [];
      return list.map((e) => CarBrand.fromJson(e as Map<String, dynamic>)).toList();
    }

    throw Exception('Failed to fetch car brands (${res.statusCode})');
  }

  /// Fetch models for given brand
  Future<List<CarModel>> fetchModelsByBrand(String brandId) async {
    final url = Uri.parse('$baseServerUrl/car/model/$brandId');

    final res = await _apiClient.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    print('Models Response Status: ${res.statusCode}');
    print('Models Response Body: ${res.body}');

    if (res.statusCode != 200) {
      throw Exception('Failed to fetch models (${res.statusCode})');
    }

    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final List data = decoded['data'] ?? [];
    return data.map((e) => CarModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Create car linked to user profile
  Future<Map<String, dynamic>> createCar({
    required String brandId,
    required String carModelId,
    required String transmission,
    required String fuel,
  }) async {
    final url = Uri.parse('$baseServerUrl/car/create');

    final body = jsonEncode({
      'brandId': brandId,
      'carModelId': carModelId,
      'transmission': transmission,
      'fuel': fuel,
    });

    print('Create Car Request: $body');

    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    print('Create Car Response Status: ${res.statusCode}');
    print('Create Car Response Body: ${res.body}');

    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 201 || res.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Failed to create car');
    }
  }

  /// Fetch all cars saved by logged-in user
  Future<List<UserCar>> fetchUserCars() async {
    final url = Uri.parse('$baseServerUrl/car/');

    final res = await _apiClient.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    print('User Cars Response Status: ${res.statusCode}');
    print('User Cars Response Body: ${res.body}');

    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200) {
      final List list = data['data'] ?? [];
      return list.map((e) => UserCar.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception(data['message'] ?? 'Failed to fetch cars');
    }
  }

  /// Get specific car by ID
  Future<UserCar> fetchCarById(String carId) async {
    final url = Uri.parse('$baseServerUrl/car/$carId');

    final res = await _apiClient.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200) {
      return UserCar.fromJson(data['data'] as Map<String, dynamic>);
    } else {
      throw Exception(data['message'] ?? 'Failed to fetch car details');
    }
  }

  /// Update car details
  Future<Map<String, dynamic>> updateCar({
    required String carId,
    String? brandId,
    String? carModelId,
    String? transmission,
    String? fuel,
  }) async {
    final url = Uri.parse('$baseServerUrl/car/update/$carId');

    final body = <String, dynamic>{};
    if (brandId != null) body['brandId'] = brandId;
    if (carModelId != null) body['carModelId'] = carModelId;
    if (transmission != null) body['transmission'] = transmission;
    if (fuel != null) body['fuel'] = fuel;

    final res = await _apiClient.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Failed to update car');
    }
  }

  /// Delete car
  Future<bool> deleteCar({required String carId}) async {
    final url = Uri.parse('$baseServerUrl/car/delete/$carId');

    final res = await _apiClient.delete(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (res.statusCode == 200) {
      return true;
    } else {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      throw Exception(data['message'] ?? 'Failed to delete car');
    }
  }
}
