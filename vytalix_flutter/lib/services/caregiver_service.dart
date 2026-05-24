import 'dart:convert';
import 'api_service.dart';

class CaregiverService {
  final ApiService _apiService = ApiService();

  Future<List<dynamic>> getCaregivers(String userId) async {
    try {
      final response = await _apiService.get('/caregivers?user_id=$userId');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      print('Error fetching caregivers: $e');
      return [];
    }
  }

  Future<bool> addCaregiver(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.post('/caregivers/add', data);
      return response.statusCode == 201;
    } catch (e) {
      print('Error adding caregiver: $e');
      return false;
    }
  }

  Future<bool> respondInvitation(String assignmentId, String status) async {
    try {
      final response = await _apiService.post('/caregivers/respond', {
        'assignment_id': assignmentId,
        'status': status,
      });
      return response.statusCode == 200;
    } catch (e) {
      print('Error responding to invitation: $e');
      return false;
    }
  }

  Future<bool> deleteCaregiver(String assignmentId) async {
    try {
      final response = await _apiService.post('/caregivers/delete', {
        'assignment_id': assignmentId,
      });
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting caregiver: $e');
      return false;
    }
  }
}
