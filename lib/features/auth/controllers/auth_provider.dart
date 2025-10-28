import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/models/user_model.dart';
import '../../../core/services/api_client.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/storage/local_storage.dart';

class AuthProvider extends ChangeNotifier {
  late final AuthService _authService;
  late final ApiClient _apiClient;

  VUser? _user;
  String? _accessToken;
  String? _refreshToken;
  bool _isLoading = false;

  AuthProvider() {
    _apiClient = ApiClient(http.Client(), this);
    _authService = AuthService(_apiClient);
  }

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null && _accessToken != null;
  VUser? get user => _user;
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;

  /// Auto-login on app start
  Future<void> tryAutoLogin() async {
    print('[AuthProvider] tryAutoLogin started');
    try {
      _user = await LocalStorage.getUser();
      _accessToken = await LocalStorage.getAccessToken();
      _refreshToken = await LocalStorage.getRefreshToken();

      print('[AuthProvider] tryAutoLogin success - User: ${_user?.name}');
    } catch (e) {
      print('[AuthProvider] tryAutoLogin error: $e');
      _user = null;
      _accessToken = null;
      _refreshToken = null;
    }
    notifyListeners();
  }

  /// Login with email or phone
  Future<void> login({
    String? email,
    String? phoneNo,
    required String password,
    String role = 'user',
  }) async {
    print('[AuthProvider] login started');
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _authService.login(
        email: email,
        phoneNo: phoneNo,
        password: password,
        role: role,
      );

      print('[AuthProvider] login response received: ${data.keys}');

      // Parse response based on actual API structure
      final user = VUser.fromJson(data['data']['user']);
      final accessToken = data['data']['accessToken'];
      final refreshToken = data['data']['refreshToken'];

      await LocalStorage.saveAuthData(
        user: user,
        accessToken: accessToken,
        refreshToken: refreshToken,
      );

      _user = user;
      _accessToken = accessToken;
      _refreshToken = refreshToken;

      print('[AuthProvider] login success - User: ${user.name}');
    } catch (e) {
      print('[AuthProvider] login error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Login with phone number (convenience method)
  Future<void> loginWithPhone(String phoneNo, String password) async {
    return login(phoneNo: phoneNo, password: password);
  }

  /// Login with email (convenience method)
  Future<void> loginWithEmail(String email, String password) async {
    return login(email: email, password: password);
  }

  /// Create new user account
  Future<void> createUser({
    required String name,
    required String email,
    required String phoneNo,
    required String password,
    required String type, // 'b2c' or 'b2b'
    String? company, // Required if type is 'b2b'
  }) async {
    print('[AuthProvider] createUser started');
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.createUser(
        name: name,
        email: email,
        phoneNo: phoneNo,
        password: password,
        type: type,
        company: company,
      );
      print('[AuthProvider] createUser success');
    } catch (e) {
      print('[AuthProvider] createUser error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update user profile
  Future<void> updateUser({
    String? name,
    String? email,
    String? phoneNo,
    String? password,
  }) async {
    if (_user == null) {
      throw Exception('No user logged in');
    }

    print('[AuthProvider] updateUser started');
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _authService.updateUser(
        userId: _user!.id,
        name: name,
        email: email,
        phoneNo: phoneNo,
        password: password,
      );

      // Update local user data
      final updatedUser = VUser.fromJson(data['data']);
      await applyUpdatedUser(updatedUser);

      print('[AuthProvider] updateUser success');
    } catch (e) {
      print('[AuthProvider] updateUser error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Logout user
  Future<void> logout() async {
    print('[AuthProvider] logout started');

    // Don't try to call logout API if we don't have a token
    if (_accessToken != null) {
      try {
        await _authService.logout();
        print('[AuthProvider] logout API call success');
      } catch (e) {
        print('[AuthProvider] logout API call error (ignored): $e');
        // Continue with local logout even if API fails
      }
    }

    // Clear all local data
    _user = null;
    _accessToken = null;
    _refreshToken = null;

    try {
      await LocalStorage.clear();
      print('[AuthProvider] local storage cleared');
    } catch (e) {
      print('[AuthProvider] error clearing storage: $e');
    }

    print('[AuthProvider] logout success');
    notifyListeners();
  }

  /// Refresh access token using refresh token
  Future<void> refreshAccessToken() async {
    print('[AuthProvider] refreshAccessToken started');

    if (_refreshToken == null) {
      print('[AuthProvider] no refresh token, logging out');
      await logout();
      return;
    }

    try {
      final data = await _authService.refreshToken(_refreshToken!);

      print('[AuthProvider] refresh response: ${data.keys}');

      _accessToken = data['data']['accessToken'];
      _refreshToken = data['data']['refreshToken'];

      if (_user != null) {
        await LocalStorage.saveAuthData(
          user: _user!,
          accessToken: _accessToken!,
          refreshToken: _refreshToken!,
        );
      }

      print('[AuthProvider] refreshAccessToken success');
      notifyListeners();
    } catch (e) {
      print('[AuthProvider] refreshAccessToken error: $e');
      // If refresh fails, logout user
      await logout();
      rethrow;
    }
  }

  /// Verify if current token is valid
  Future<bool> verifyToken() async {
    if (_accessToken == null) {
      print('[AuthProvider] verifyToken: no token');
      return false;
    }

    try {
      final isValid = await _authService.verifyToken(accessToken.toString());
      print('[AuthProvider] verifyToken: $isValid');
      return isValid;
    } catch (e) {
      print('[AuthProvider] verifyToken error: $e');
      return false;
    }
  }

  /// Get current user details from server
  Future<void> fetchUserDetails() async {
    if (_accessToken == null) {
      throw Exception('No access token available');
    }

    print('[AuthProvider] fetchUserDetails started');
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _authService.getMyDetails();
      final updatedUser = VUser.fromJson(data['data']);
      await applyUpdatedUser(updatedUser);

      print('[AuthProvider] fetchUserDetails success');
    } catch (e) {
      print('[AuthProvider] fetchUserDetails error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Apply updated user data (used after profile updates)
  Future<void> applyUpdatedUser(VUser newUser) async {
    print('[AuthProvider] applyUpdatedUser started');
    _user = newUser;

    if (_accessToken != null && _refreshToken != null) {
      await LocalStorage.saveAuthData(
        user: newUser,
        accessToken: _accessToken!,
        refreshToken: _refreshToken!,
      );
    }

    print('[AuthProvider] applyUpdatedUser success');
    notifyListeners();
  }

  /// Update user's car ID (called after /car/create)
  Future<void> setCarId(String carId) async {
    if (_user == null) {
      print('[AuthProvider] setCarId: no user logged in');
      return;
    }

    print('[AuthProvider] setCarId: $carId');
    _user = _user!.copyWith(car: carId);
    await LocalStorage.updateUser(_user!);

    print('[AuthProvider] setCarId success');
    notifyListeners();
  }

  /// Clear any error states
  void clearError() {
    notifyListeners();
  }
}
