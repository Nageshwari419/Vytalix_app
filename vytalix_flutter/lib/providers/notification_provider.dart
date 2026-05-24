import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _service = NotificationService();
  List<dynamic> _notifications = [];
  bool _isLoading = false;

  List<dynamic> get notifications => _notifications;
  bool get isLoading => _isLoading;

  int get unreadCount => _notifications.where((n) => n['read'] == false).length;

  Future<void> fetchNotifications(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _notifications = await _service.getNotifications(userId);
    } catch (e) {
      _notifications = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String id) async {
    final success = await _service.markAsRead(id);
    if (success) {
      final index = _notifications.indexWhere((n) => n['_id'] == id);
      if (index != -1) {
        _notifications[index]['read'] = true;
        notifyListeners();
      }
    }
  }

  Future<void> markAllAsRead(String userId) async {
    final success = await _service.markAllAsRead(userId);
    if (success) {
      for (var n in _notifications) {
        n['read'] = true;
      }
      notifyListeners();
    }
  }
}
