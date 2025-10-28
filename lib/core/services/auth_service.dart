import 'dart:convert';
import '../constants/url.dart';
import 'api_client.dart';

class AuthService {
  final ApiClient _apiClient;

  AuthService(this._apiClient);

  /// Login with email or phone
  Future<Map<String, dynamic>> login({
    String? email,
    String? phoneNo,
    required String password,
    String role = 'user',
  }) async {
    if (email == null && phoneNo == null) {
      throw Exception('Either email or phoneNo must be provided');
    }

    final url = Uri.parse('$baseServerUrl/auth/login');

    final body = <String, dynamic>{
      'role': role,
      'password': password,
    };

    if (email != null) body['email'] = email;
    if (phoneNo != null) body['phoneNo'] = phoneNo;

    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    final data = jsonDecode(res.body);

    if (res.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Login failed');
    }
  }

  /// Login with phone (convenience method)
  Future<Map<String, dynamic>> loginWithPhone(String phoneNo, String password) async {
    return login(phoneNo: phoneNo, password: password, role: 'user');
  }

  /// Login with email (convenience method)
  Future<Map<String, dynamic>> loginWithEmail(String email, String password) async {
    return login(email: email, password: password, role: 'user');
  }

  /// Create new user account
  Future<Map<String, dynamic>> createUser({
    required String name,
    required String email,
    required String phoneNo,
    required String password,
    required String type,
    String? company,
  }) async {
    final url = Uri.parse('$baseServerUrl/user/createUser');

    final body = {
      'name': name,
      'email': email,
      'phoneNo': phoneNo,
      'password': password,
      'type': type,
    };

    if (company != null) body['company'] = company;

    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    final data = jsonDecode(res.body);

    if (res.statusCode == 200 || res.statusCode == 201) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Failed to create user');
    }
  }

  /// Update user profile
  Future<Map<String, dynamic>> updateUser({
    required String userId,
    String? name,
    String? email,
    String? phoneNo,
    String? password,
  }) async {
    final url = Uri.parse('$baseServerUrl/user/update');

    final body = {'userId': userId};
    if (name != null) body['name'] = name;
    if (email != null) body['email'] = email;
    if (phoneNo != null) body['phoneNo'] = phoneNo;
    if (password != null) body['password'] = password;

    final res = await _apiClient.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    final data = jsonDecode(res.body);

    if (res.statusCode == 201 || res.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Failed to update user');
    }
  }

  /// Get logged-in user details
  Future<Map<String, dynamic>> getMyDetails() async {
    final url = Uri.parse('$baseServerUrl/auth/my-details');

    final res = await _apiClient.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    final data = jsonDecode(res.body);

    if (res.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Failed to fetch user details');
    }
  }

  /// Refresh access token
  Future<Map<String, dynamic>> refreshToken(String refreshToken) async {
    final url = Uri.parse('$baseServerUrl/auth/refresh-token');

    print('[AuthService] Attempting token refresh...');

    final res = await _apiClient.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'refreshToken': refreshToken}),
    );

    print('[AuthService] Refresh response status: ${res.statusCode}');
    print('[AuthService] Refresh response body: ${res.body}');

    // Check if response is HTML
    if (res.body.trim().startsWith('<!DOCTYPE') ||
        res.body.trim().startsWith('<html')) {
      print('[AuthService] ERROR: Refresh endpoint returned HTML');
      throw Exception('Refresh token endpoint not found or returning error page');
    }

    final data = jsonDecode(res.body);

    if (res.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Token refresh failed');
    }
  }

  /// Logout user
  Future<void> logout() async {
    final url = Uri.parse('$baseServerUrl/auth/logout');

    try {
      final res = await _apiClient.post(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (res.statusCode != 200) {
        print('Logout API failed: ${res.statusCode}');
      }
    } catch (e) {
      print('Logout network error: $e');
    }
  }

  /// Verify token validity
  Future<bool> verifyToken(String accessToken) async {
    try {
      await getMyDetails();
      return true;
    } catch (e) {
      return false;
    }
  }
}
