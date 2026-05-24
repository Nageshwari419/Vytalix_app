import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class NotificationService {
  final ApiService _apiService = ApiService();

  Future<List<dynamic>> getNotifications(String userId, {bool unreadOnly = false}) async {
    try {
      final res = await _apiService.get('/notifications?user_id=$userId&unread=$unreadOnly');
      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> markAsRead(String notificationId) async {
    try {
      final res = await _apiService.put('/notifications/$notificationId/read', {});
      return res.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> markAllAsRead(String userId) async {
    try {
      final res = await _apiService.put('/notifications/read-all', {'user_id': userId});
      return res.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
  Future<bool> createNotification(String userId, String title, String message, String type) async {
    try {
      final res = await _apiService.post('/notifications', {
        'user_id': userId,
        'title': title,
        'message': message,
        'type': type,
      });
      return res.statusCode == 201;
    } catch (e) {
      return false;
    }
  }
}
