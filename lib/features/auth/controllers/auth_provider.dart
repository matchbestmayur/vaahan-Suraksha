import 'package:flutter/material.dart';
import '../../../core/models/user_model.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/storage/local_storage.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  VUser? _user;
  String? _accessToken;
  String? _refreshToken;
  bool _isLoading = false;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null && _accessToken != null;
  VUser? get user => _user;
  String? get accessToken => _accessToken;

  Future<void> tryAutoLogin() async {
    _user = await LocalStorage.getUser();
    _accessToken = await LocalStorage.getAccessToken();
    try {
      _refreshToken = await LocalStorage.getRefreshToken();
    } catch (_) {
      _refreshToken = null;
    }
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _authService.login(email: email, password: password);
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
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signup(String name, String email, String phone, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.signup(name: name, email: email, phoneNo: phone, password: password);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _user = null;
    _accessToken = null;
    _refreshToken = null;
    await LocalStorage.clear();
    notifyListeners();
  }

  /// ✅ used after profile update
  Future<void> applyUpdatedUser(VUser newUser) async {
    _user = newUser;
    await LocalStorage.saveAuthData(
      user: newUser,
      accessToken: _accessToken ?? '',
      refreshToken: _refreshToken ?? '',
    );
    notifyListeners();
  }

  /// ✅ call after /car/create to persist car id so user skips selection next time
  Future<void> setCarId(String carId) async {
    if (_user == null) return;
    _user = _user!.copyWith(car: carId);
    await LocalStorage.updateUser(_user!);  // ✅ write just the user
    notifyListeners();
  }

}
