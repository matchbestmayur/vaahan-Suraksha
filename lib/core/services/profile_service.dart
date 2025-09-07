import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/url.dart';
import '../models/user_model.dart';

class ProfileService {
  Future<VUser> updateProfile({
    required String userId,
    required String name,
    required String email,
    required String phoneNo,
    String? password,         // optional
    String? accessToken,      // optional; attach if you have it
  }) async {
    final url = Uri.parse('$baseServerUrl/user/update');

    final body = <String, dynamic>{
      'userId': userId,
      'name': name,
      'email': email,
      'phoneNo': phoneNo,
    };
    if (password != null && password.trim().isNotEmpty) {
      body['password'] = password.trim();
    }

    final headers = {
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };

    final res = await http.put(url, headers: headers, body: jsonEncode(body));
    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200 || res.statusCode == 201) {
      return VUser.fromJson(data['data'] as Map<String, dynamic>);
    } else {
      throw Exception(data['message'] ?? 'Profile update failed');
    }
  }
}
