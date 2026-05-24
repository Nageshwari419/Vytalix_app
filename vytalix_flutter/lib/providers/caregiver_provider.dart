import 'package:flutter/material.dart';
import '../services/caregiver_service.dart';

class CaregiverProvider with ChangeNotifier {
  final CaregiverService _caregiverService = CaregiverService();
  List<dynamic> _caregivers = [];
  bool _isLoading = false;

  List<dynamic> get caregivers => _caregivers;
  bool get isLoading => _isLoading;

  Future<void> fetchCaregivers(String userId) async {
    _isLoading = true;
    notifyListeners();
    _caregivers = await _caregiverService.getCaregivers(userId);
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> inviteCaregiver(Map<String, dynamic> data) async {
    final success = await _caregiverService.addCaregiver(data);
    if (success) {
      if (data['user_id'] != null) {
        await fetchCaregivers(data['user_id']);
      }
    }
    return success;
  }

  Future<bool> respondInvitation(String assignmentId, String status, String userId) async {
    final success = await _caregiverService.respondInvitation(assignmentId, status);
    if (success) {
      await fetchCaregivers(userId);
    }
    return success;
  }

  Future<bool> deleteCaregiver(String assignmentId, String userId) async {
    final success = await _caregiverService.deleteCaregiver(assignmentId);
    if (success) {
      await fetchCaregivers(userId);
    }
    return success;
  }
}
