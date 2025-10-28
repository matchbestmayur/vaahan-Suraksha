import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/url.dart';
import '../models/user_model.dart';
import 'api_client.dart';

class ProfileService {
  final ApiClient _apiClient;

  ProfileService(this._apiClient);

  // Update profile
  Future<VUser> updateProfile({
    required String userId,
    required String name,
    required String email,
    required String phoneNo,
    String? password,         // optional
    String? accessToken,      // optional; attach if you have it
  }) async {
    final url = Uri.parse('$baseServerUrl/user/update-profile');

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

    final res = await _apiClient.put(url, headers: headers, body: jsonEncode(body));
    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200 || res.statusCode == 201) {
      return VUser.fromJson(data['data'] as Map<String, dynamic>);
    } else {
      throw Exception(data['message'] ?? 'Profile update failed');
    }
  }

  // Fetch user profile
  Future<VUser> getProfile({
    required String userId,
    String? accessToken,
  }) async {
    final url = Uri.parse('$baseServerUrl/user/get-profile');

    final headers = {
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };

    final res = await _apiClient.get(url, headers: headers);
    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200) {
      return VUser.fromJson(data['data'] as Map<String, dynamic>);
    } else {
      throw Exception(data['message'] ?? 'Failed to fetch profile');
    }
  }

  // Delete user profile
  Future<bool> deleteProfile({
    required String userId,
    String? accessToken,
  }) async {
    final url = Uri.parse('$baseServerUrl/user/delete-account');

    final headers = {
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };

    final res = await _apiClient.delete(url, headers: headers);

    if (res.statusCode == 200) {
      return true;
    } else {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      throw Exception(data['message'] ?? 'Failed to delete profile');
    }
  }

  // Get user preferences
  Future<Map<String, dynamic>> getUserPreferences({
    required String userId,
    String? accessToken,
  }) async {
    final url = Uri.parse('$baseServerUrl/user/preferences');

    final headers = {
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };

    final res = await _apiClient.get(url, headers: headers);
    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200) {
      return data['data'] ?? {};
    } else {
      throw Exception(data['message'] ?? 'Failed to fetch preferences');
    }
  }

  // Update user preferences
  Future<Map<String, dynamic>> updateUserPreferences({
    required String userId,
    required Map<String, dynamic> preferences,
    String? accessToken,
  }) async {
    final url = Uri.parse('$baseServerUrl/user/preferences');

    final headers = {
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };

    final body = jsonEncode({'preferences': preferences});

    final res = await _apiClient.put(url, headers: headers, body: body);
    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200 || res.statusCode == 201) {
      return data['data'] ?? {};
    } else {
      throw Exception(data['message'] ?? 'Failed to update preferences');
    }
  }

  // Upload profile picture
  Future<String> uploadProfilePicture({
    required String userId,
    required String imagePath,
    String? accessToken,
  }) async {
    final url = Uri.parse('$baseServerUrl/user/upload-profile-picture');

    final request = http.MultipartRequest('POST', url);

    if (accessToken != null && accessToken.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $accessToken';
    }

    request.files.add(await http.MultipartFile.fromPath('profilePicture', imagePath));

    final streamedResponse = await request.send();
    final res = await http.Response.fromStream(streamedResponse);
    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200 || res.statusCode == 201) {
      return data['data']['profilePictureUrl'] ?? '';
    } else {
      throw Exception(data['message'] ?? 'Failed to upload profile picture');
    }
  }

  // Change password
  Future<bool> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
    String? accessToken,
  }) async {
    final url = Uri.parse('$baseServerUrl/user/change-password');

    final headers = {
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };

    final body = jsonEncode({
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });

    final res = await _apiClient.put(url, headers: headers, body: body);
    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200) {
      return true;
    } else {
      throw Exception(data['message'] ?? 'Failed to change password');
    }
  }

  // Deactivate account (soft delete)
  Future<bool> deactivateAccount({
    required String userId,
    String? accessToken,
  }) async {
    final url = Uri.parse('$baseServerUrl/user/deactivate-account');

    final headers = {
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };

    final res = await _apiClient.put(url, headers: headers);

    if (res.statusCode == 200) {
      return true;
    } else {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      throw Exception(data['message'] ?? 'Failed to deactivate account');
    }
  }
}
