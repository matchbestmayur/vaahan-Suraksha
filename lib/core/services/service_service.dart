import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/url.dart';
import '../models/service_model.dart';

class ServiceService {
  Future<List<ServiceModel>> fetchServices() async {
    final url = Uri.parse('$baseServerUrl/service');

    final res = await http.get(url);

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      final List data = decoded['data'] ?? [];
      return data.map((item) => ServiceModel.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load services: ${res.statusCode}');
    }
  }
}
