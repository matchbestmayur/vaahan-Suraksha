import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/url.dart';
import '../models/car_brand.dart';
import '../models/user_car.dart';

class CarService {

  // all brand
  Future<List<CarBrand>> fetchBrands() async {
    final url = Uri.parse('$baseServerUrl/car/brand');
    final res = await http.get(url);

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final List list = decoded['data'] ?? [];
      return list.map((e) => CarBrand.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to fetch car brands (${res.statusCode})');
  }

  // models-by-brand
  Future<List<CarModel>> fetchModelsByBrand(String brandId) async {
    final url = Uri.parse('$baseServerUrl/car/model/$brandId');
    final res = await http.get(url);
    if (res.statusCode != 200) {
      throw Exception('Failed to fetch models (${res.statusCode})');
    }
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final List data = decoded['data'] ?? [];
    return data.map((e) => CarModel.fromJson(e as Map<String, dynamic>)).toList();
  }


  // create car
  Future<Map<String, dynamic>> createCar({
    required String brandId,
    required String carModelId,
    required String transmission, // "Automatic" | "Manual"
    required String fuel,         // "Petrol" | "Diesel" | "CNG"
    String? accessToken,          // if backend later requires auth
  }) async {
    final url = Uri.parse('$baseServerUrl/car/create');
    final headers = {
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };
    final body = jsonEncode({
      'brandId': brandId,
      'carModelId': carModelId,
      'transmission': transmission,
      'fuel': fuel,
    });

    final res = await http.post(url, headers: headers, body: body);
    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 201) {
      return data; // includes data + message
    } else {
      throw Exception(data['message'] ?? 'Failed to create car');
    }
  }


  Future<List<UserCar>> fetchUserCars({String? accessToken}) async {
    final url = Uri.parse('$baseServerUrl/car');
    final headers = {
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };

    final res = await http.get(url, headers: headers);
    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200) {
      final List list = data['data'] ?? [];
      return list.map((e) => UserCar.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception(data['message'] ?? 'Failed to fetch cars');
    }
  }

}
