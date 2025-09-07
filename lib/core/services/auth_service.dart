import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/url.dart';
import '../models/user_model.dart';

class AuthService {
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseServerUrl/auth/login');
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password, 'role': 'user'}),
    );

    final data = jsonDecode(res.body);
    if (res.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Login failed');
    }
  }

  Future<String> signup({
    required String name,
    required String email,
    required String phoneNo,
    required String password,
  }) async {
    final url = Uri.parse('$baseServerUrl/user/createUser');
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'phoneNo': phoneNo,
        'password': password,
        'type': 'b2c'
      }),
    );

    final data = jsonDecode(res.body);
    if (res.statusCode == 200 || res.statusCode == 201) {
      return data['message'] ?? 'Signup successful';
    } else {
      throw Exception(data['message'] ?? 'Signup failed');
    }
  }
}
