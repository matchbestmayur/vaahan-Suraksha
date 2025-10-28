import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../features/auth/controllers/auth_provider.dart';


class ApiClient {
  final http.Client _client;
  final AuthProvider _authProvider;

  bool _isRefreshing = false;
  final List<Completer<void>> _refreshCompleters = [];

  ApiClient(this._client, this._authProvider);

  /// Main request handler with automatic token refresh
  Future<http.Response> _sendRequest(
      Future<http.Response> Function() request,
      ) async {
    try {
      var response = await request();

      print('[ApiClient] Response status: ${response.statusCode}');

      // Check if response is HTML (error page)
      if (response.body.trim().startsWith('<!DOCTYPE') ||
          response.body.trim().startsWith('<html')) {
        print('[ApiClient] ERROR: Server returned HTML instead of JSON');
        print('[ApiClient] Response preview: ${response.body.substring(0, 200)}');
        throw Exception('Server error: API returned HTML instead of JSON. Check if the endpoint exists.');
      }

      // Check if token expired (401 Unauthorized)
      if (response.statusCode == 401 && _authProvider.isLoggedIn) {
        print('[ApiClient] 401 Unauthorized - attempting token refresh');

        // Wait if another request is already refreshing the token
        if (_isRefreshing) {
          await _waitForRefresh();
          return await request();
        }

        _isRefreshing = true;

        try {
          // Check if refresh token exists
          if (_authProvider.refreshToken == null) {
            print('[ApiClient] No refresh token available');
            throw Exception('No refresh token available');
          }

          // Refresh the access token
          await _authProvider.refreshAccessToken();

          _completeRefreshWaiters();

          // Retry the original request with new token
          response = await request();
        } catch (refreshError) {
          print('[ApiClient] Token refresh failed: $refreshError');
          _completeRefreshWaitersWithError(refreshError);

          // If refresh fails, logout user
          await _authProvider.logout();
          throw Exception('Session expired. Please login again.');
        } finally {
          _isRefreshing = false;
        }
      }

      return response;
    } catch (e) {
      print('[ApiClient] Request error: $e');
      rethrow;
    }
  }

  Future<void> _waitForRefresh() async {
    final completer = Completer<void>();
    _refreshCompleters.add(completer);
    await completer.future;
  }

  void _completeRefreshWaiters() {
    for (var completer in _refreshCompleters) {
      if (!completer.isCompleted) {
        completer.complete();
      }
    }
    _refreshCompleters.clear();
  }

  void _completeRefreshWaitersWithError(Object error) {
    for (var completer in _refreshCompleters) {
      if (!completer.isCompleted) {
        completer.completeError(error);
      }
    }
    _refreshCompleters.clear();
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
