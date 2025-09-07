import 'package:flutter/material.dart';
import '../../../core/services/profile_service.dart';
import '../../../core/models/user_model.dart';
import '../../auth/controllers/auth_provider.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileService _svc = ProfileService();
  final AuthProvider auth;

  ProfileProvider({required this.auth});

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
        accessToken: auth.accessToken, // attach if needed
      );

      await auth.applyUpdatedUser(updated); // keep app state & storage in sync
      return updated;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
