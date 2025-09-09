import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  UserModel? get user => _user;

  Future<bool> login(String email, String password) async {
    final result = await _authService.login(email, password);
    if (result != null) {
      _user = result;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> register(String email, String name, String password) async {
    final result = await _authService.register(email, name, password);
    if (result != null) {
      _user = result;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> updateProfile(String name, String email) async {
    if (_user == null) return false;
    final result = await _authService.updateProfile(_user!.id, name, email);
    if (result != null) {
      _user = result;
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    _user = null;
    notifyListeners();
  }
}
