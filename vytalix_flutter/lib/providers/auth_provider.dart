import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/profile.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _user;
  UserProfile? _profile;
  String? _token;
  bool _isLoading = false;

  User? get user => _user;
  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    _isLoading = true;
    notifyListeners();

    final session = await _authService.getSession();
    if (session != null) {
      _user = session['user'];
      _profile = session['profile'];
      _token = session['token'];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.login(email, password);
    if (result['success'] == true && result['twoStepRequired'] != true) {
      _user = result['user'];
      _profile = result['profile'];
    }

    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.register(data);

    return result;
  }

  Future<Map<String, dynamic>> fetchProfile() async {
    if (_user == null) return {'success': false, 'message': 'Not logged in'};
    
    _isLoading = true;
    notifyListeners();

    final result = await _authService.fetchProfile(_user!.id);
    if (result['success']) {
      _user = result['user'];
      _profile = result['profile'];
    }

    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.updateProfile(data);
    if (result['success']) {
      // Refresh local session to get latest data from server
      await fetchProfile();
    }

    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _profile = null;
    _token = null;
    notifyListeners();
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    _isLoading = true;
    notifyListeners();
    final result = await _authService.forgotPassword(email);
    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<Map<String, dynamic>> resetPassword(String email, String newPassword) async {
    _isLoading = true;
    notifyListeners();
    final result = await _authService.resetPassword(email, newPassword);
    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<Map<String, dynamic>> sendOTP(String email) async {
    _isLoading = true;
    notifyListeners();
    final result = await _authService.sendOTP(email);
    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<Map<String, dynamic>> verifyOTP(String email, String otp) async {
    _isLoading = true;
    notifyListeners();
    final result = await _authService.verifyOTP(email, otp);
    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<Map<String, dynamic>> verifyLogin(String email, String otp) async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.verifyLogin(email, otp);
    if (result['success'] == true) {
      _user = result['user'];
      _profile = result['profile'];
    }

    _isLoading = false;
    return result;
  }

  Future<Map<String, dynamic>> sendPhoneOTP(String phone) async {
    _isLoading = true;
    notifyListeners();
    final result = await _authService.sendPhoneOTP(phone);
    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<Map<String, dynamic>> verifyPhoneOTP(String phone, String otp) async {
    _isLoading = true;
    notifyListeners();
    final result = await _authService.verifyPhoneOTP(phone, otp);
    _isLoading = false;
    notifyListeners();
    return result;
  }
}
