import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../features/auth/controllers/auth_provider.dart';


class ApiClient {
  final http.Client _client;
  final AuthProvider _authProvider;

  ApiClient(this._client, this._authProvider);

  Future<http.Response> _sendRequest(
      Future<http.Response> Function() request,
      ) async {
    try {
      var response = await request();

      print('[ApiClient] Response status: ${response.statusCode}');

      // Check if response is HTML (error page)
      if (response.body.trim().startsWith('<!DOCTYPE') ||
          response.body.trim().startsWith('<html>')) {
        print('[ApiClient] ERROR: Server returned HTML instead of JSON');
        print('[ApiClient] Response preview: ${response.body.substring(0, 200)}');
        throw Exception('Server error: API returned HTML instead of JSON. Check if the endpoint exists.');
      }

      // If token expired, the caller should handle the 401 and logout the user.
      if (response.statusCode == 401) {
        print('[ApiClient] 401 Unauthorized - User should be logged out.');
        // The caller of the ApiClient methods should handle this exception and logout the user.
        throw Exception('Unauthorized. Please login again.');
      }

      return response;
    } catch (e) {
      print('[ApiClient] Request error: $e');
      rethrow;
    }
  }

  /// GET request
  Future<http.Response> get(
      Uri url, {
        Map<String, String>? headers,
      }) async {
    return _sendRequest(() async {
      final requestHeaders = {
        ...?headers,
        if (_authProvider.accessToken != null)
          'Authorization': 'Bearer ${_authProvider.accessToken}',
      };
      print('[ApiClient] GET: $url');
      return await _client.get(url, headers: requestHeaders);
    });
  }

  /// POST request
  Future<http.Response> post(
      Uri url, {
        Map<String, String>? headers,
        Object? body,
      }) async {
    return _sendRequest(() async {
      final requestHeaders = {
        ...?headers,
        if (_authProvider.accessToken != null)
          'Authorization': 'Bearer ${_authProvider.accessToken}',
      };
      print('[ApiClient] POST: $url');
      return await _client.post(url, headers: requestHeaders, body: body);
    });
  }

  /// PUT request
  Future<http.Response> put(
      Uri url, {
        Map<String, String>? headers,
        Object? body,
      }) async {
    return _sendRequest(() async {
      final requestHeaders = {
        ...?headers,
        if (_authProvider.accessToken != null)
          'Authorization': 'Bearer ${_authProvider.accessToken}',
      };
      print('[ApiClient] PUT: $url');
      return await _client.put(url, headers: requestHeaders, body: body);
    });
  }

  /// DELETE request
  Future<http.Response> delete(
      Uri url, {
        Map<String, String>? headers,
        Object? body,
      }) async {
    return _sendRequest(() async {
      final requestHeaders = {
        ...?headers,
        if (_authProvider.accessToken != null)
          'Authorization': 'Bearer ${_authProvider.accessToken}',
      };
      print('[ApiClient] DELETE: $url');
      return await _client.delete(url, headers: requestHeaders, body: body);
    });
  }

  /// PATCH request
  Future<http.Response> patch(
      Uri url, {
        Map<String, String>? headers,
        Object? body,
      }) async {
    return _sendRequest(() async {
      final requestHeaders = {
        ...?headers,
        if (_authProvider.accessToken != null)
          'Authorization': 'Bearer ${_authProvider.accessToken}',
      };
      print('[ApiClient] PATCH: $url');
      return await _client.patch(url, headers: requestHeaders, body: body);
    });
  }

  void close() {
    _client.close();
  }
}