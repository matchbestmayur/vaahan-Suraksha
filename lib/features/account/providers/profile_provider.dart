import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/services/api_client.dart';
import '../../../core/services/profile_service.dart';
import '../../../core/models/user_model.dart';
import '../../auth/controllers/auth_provider.dart';

class ProfileProvider extends ChangeNotifier {
  late final ProfileService _svc;
  final AuthProvider auth;

  ProfileProvider({required this.auth}) {
    _svc = ProfileService(ApiClient(http.Client(), auth));
  }

  bool _loading = false;
  String? _error;

  bool get isLoading => _loading;
  String? get error => _error;

  Future<VUser> update({
    required String name,
    required String email,
    required String phoneNo,
    String? password,
  }) async {
    if (auth.user == null) {
      throw Exception('Not logged in');
    }

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final updated = await _svc.updateProfile(
        userId: auth.user!.id,
        name: name,
        email: email,
        phoneNo: phoneNo,
        password: password,
        accessToken: auth.accessToken,
      );
      await auth.applyUpdatedUser(updated);
      return updated;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ✅ Fetch profile method
  Future<VUser> fetchProfile() async {
    if (auth.user == null) throw Exception('Not logged in');
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final profile = await _svc.getProfile(
        userId: auth.user!.id,
        accessToken: auth.accessToken,
      );
      await auth.applyUpdatedUser(profile);
      return profile;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ✅ Delete account method
  Future<bool> deleteAccount() async {
    if (auth.user == null) throw Exception('Not logged in');
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _svc.deleteProfile(
        userId: auth.user!.id,
        accessToken: auth.accessToken,
      );
      await auth.logout();
      return res;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ✅ Fetch preferences method
  Future<Map<String, dynamic>> fetchPreferences() async {
    if (auth.user == null) throw Exception('Not logged in');
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await _svc.getUserPreferences(
        userId: auth.user!.id,
        accessToken: auth.accessToken,
      );
      return prefs;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ✅ Update preferences method
  Future<Map<String, dynamic>> updatePreferences(Map<String, dynamic> prefs) async {
    if (auth.user == null) throw Exception('Not logged in');
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final updated = await _svc.updateUserPreferences(
        userId: auth.user!.id,
        preferences: prefs,
        accessToken: auth.accessToken,
      );
      return updated;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ✅ Upload profile image method
  Future<String> uploadProfileImage(String imagePath) async {
    if (auth.user == null) throw Exception('Not logged in');
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final url = await _svc.uploadProfilePicture(
        userId: auth.user!.id,
        imagePath: imagePath,
        accessToken: auth.accessToken,
      );
      await fetchProfile(); // refresh profile after image upload
      return url;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ✅ Change password method
  Future<bool> changePassword(String currentPwd, String newPwd) async {
    if (auth.user == null) throw Exception('Not logged in');
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final changed = await _svc.changePassword(
        userId: auth.user!.id,
        currentPassword: currentPwd,
        newPassword: newPwd,
        accessToken: auth.accessToken,
      );
      return changed;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ✅ Deactivate account method
  Future<bool> deactivateAccount() async {
    if (auth.user == null) throw Exception('Not logged in');
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final deactivated = await _svc.deactivateAccount(
        userId: auth.user!.id,
        accessToken: auth.accessToken,
      );
      if (deactivated) await auth.logout();
      return deactivated;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
