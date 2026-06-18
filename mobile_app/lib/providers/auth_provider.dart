import 'package:flutter/material.dart';
import '../config/constants.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  bool _isInitializing = true;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
  String? get error => _error;
  bool get isLoggedIn => ApiService.isLoggedIn;

  Future<void> init() async {
    _isInitializing = true;
    await ApiService.loadToken();
    if (ApiService.isLoggedIn) {
      try {
        final res = await ApiService.get(ApiConstants.profile);
        _user = User.fromJson(res['data']);
      } catch (_) {
        await ApiService.clearToken();
      }
    }
    _isInitializing = false;
    notifyListeners();
  }

  Future<bool> register(String email, String password, String fullName) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.post(ApiConstants.register, body: {
        'email': email,
        'password': password,
        'fullName': fullName,
      });
      final auth = AuthResponse.fromJson(res['data']);
      await ApiService.setToken(auth.token);
      _user = auth.user;
      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.post(ApiConstants.login, body: {
        'email': email,
        'password': password,
      });
      final auth = AuthResponse.fromJson(res['data']);
      await ApiService.setToken(auth.token);
      _user = auth.user;
      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await ApiService.clearToken();
    _user = null;
    notifyListeners();
  }

  Future<bool> updateProfile({String? fullName, String? studentId, String? phoneNumber}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final body = <String, dynamic>{};
      if (fullName != null) body['fullName'] = fullName;
      if (studentId != null) body['studentId'] = studentId;
      if (phoneNumber != null) body['phoneNumber'] = phoneNumber;
      await ApiService.put(ApiConstants.profile, body: body);
      await init();
      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
