import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/profile.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  static const String _userKey = 'auth_user';
  static const String _profileKey = 'auth_profile';
  static const String _tokenKey = 'auth_token';

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiService.post('/auth/login', {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          if (data['twoStepRequired'] == true) {
            return {
              'success': true,
              'twoStepRequired': true,
              'email': data['email'] ?? email
            };
          }

          if (data['user'] == null) {
            return {'success': false, 'message': 'API Parse Error: expected user data. Raw: \n${response.body}'};
          }
          final user = User.fromJson(data['user']);
          final profile = UserProfile.fromJson(data['profile'] ?? {});
          final token = data['token'];

          await _saveSession(user, profile, token);
          return {'success': true, 'user': user, 'profile': profile};
        }
        return {'success': false, 'message': data['message'] ?? 'Login failed'};
      }
      if (response.statusCode == 401 || response.statusCode == 404) {
        return {'success': false, 'message': 'Invalid email/password'};
      }
      return {'success': false, 'message': 'Server error: ${response.statusCode}'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> registrationData) async {
    try {
      final response = await _apiService.post('/auth/register', registrationData);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return {'success': true, 'message': data['message']};
        }
        return {'success': false, 'message': data['message'] ?? 'Registration failed'};
      }
      return {'success': false, 'message': 'Server error: ${response.statusCode}'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> fetchProfile(String userId) async {
    try {
      final response = await _apiService.get('/profile?user_id=$userId');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Ensure data is valid before parsing
        if (data == null || data is! Map) {
           return {'success': false, 'message': 'Invalid profile data received'};
        }

        final user = User.fromJson(data as Map<String, dynamic>);
        final profile = UserProfile.fromJson(data);
        
        // Update local session storage
        await _saveSession(user, profile, null);
        
        return {'success': true, 'user': user, 'profile': profile};
      } else if (response.statusCode == 304) {
        // If not modified, try to get from local session
        final session = await getSession();
        if (session != null && session['user'] != null) {
          return {'success': true, 'user': session['user'], 'profile': session['profile']};
        }
      }
      return {'success': false, 'message': 'Failed to fetch profile (Status: ${response.statusCode})'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<void> _saveSession(User user, UserProfile profile, String? token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
    if (token != null) {
      await prefs.setString(_tokenKey, token);
    }
  }

  Future<Map<String, dynamic>?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    final profileJson = prefs.getString(_profileKey);
    final token = prefs.getString(_tokenKey);

    if (userJson != null) {
      return {
        'user': User.fromJson(jsonDecode(userJson)),
        'profile': profileJson != null ? UserProfile.fromJson(jsonDecode(profileJson)) : null,
        'token': token,
      };
    }
    return null;
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.post('/profile/update', data);

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return {'success': true, 'message': result['message']};
      }
      final result = jsonDecode(response.body);
      return {'success': false, 'message': result['error'] ?? 'Update failed'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_profileKey);
    await prefs.remove(_tokenKey);
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await _apiService.post('/auth/forgot-password', {'email': email});
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {'success': false, 'message': 'Failed to send reset email'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> resetPassword(String email, String newPassword) async {
    try {
      final response = await _apiService.post('/auth/reset-password', {
        'email': email,
        'newPassword': newPassword,
      });
      final result = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return result;
      }
      return {
        'success': false, 
        'message': '${result['error'] ?? result['message'] ?? 'Failed to reset password'} (Status: ${response.statusCode})'
      };
    } catch (e) {
      return {'success': false, 'message': 'Connection Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> sendOTP(String email) async {
    try {
      final response = await _apiService.post('/auth/send-otp', {'email': email});
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return {'success': true, 'message': result['message']};
      }
      return {'success': false, 'message': 'Failed to send OTP'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> verifyOTP(String email, String otp) async {
    try {
      final response = await _apiService.post('/auth/verify-otp', {
        'email': email,
        'otp': otp,
      });
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return {'success': true, 'message': result['message']};
      }
      final result = jsonDecode(response.body);
      return {'success': false, 'message': result['error'] ?? 'Failed to verify OTP'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> verifyLogin(String email, String otp) async {
    try {
      final response = await _apiService.post('/auth/verify-login', {
        'email': email,
        'otp': otp,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          if (data['user'] == null) {
            return {'success': false, 'message': 'API Parse Error: expected user in verifyLogin. Raw: \n${response.body}'};
          }
          final user = User.fromJson(data['user']);
          final profile = UserProfile.fromJson(data['profile'] ?? {});
          final token = data['token'];

          await _saveSession(user, profile, token);
          return {'success': true, 'user': user, 'profile': profile};
        }
        return {'success': false, 'message': data['message'] ?? 'Login verification failed'};
      }
      final data = jsonDecode(response.body);
      return {'success': false, 'message': data['error'] ?? 'Verification failed'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> sendPhoneOTP(String phone) async {
    try {
      final response = await _apiService.post('/auth/send-phone-otp', {'phone': phone});
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return {'success': true, 'message': result['message']};
      }
      return {'success': false, 'message': 'Failed to send Phone OTP'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> verifyPhoneOTP(String phone, String otp) async {
    try {
      final response = await _apiService.post('/auth/verify-phone-otp', {
        'phone': phone,
        'otp': otp,
      });
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return {'success': true, 'message': result['message']};
      }
      final result = jsonDecode(response.body);
      return {'success': false, 'message': result['error'] ?? 'Failed to verify Phone OTP'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}
