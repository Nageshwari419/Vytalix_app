import 'dart:convert';
import '../models/health_models.dart';
import 'api_service.dart';

class HealthService {
  final ApiService _apiService = ApiService();

  // Diets
  Future<List<Diet>> getDiets(String userId) async {
    try {
      final response = await _apiService.get('/health/diets?userId=$userId');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Diet.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching diets: $e');
      return [];
    }
  }

  Future<bool> updateDietStatus(dynamic dietId, bool completed) async {
    try {
      final response = await _apiService.post('/health/diets/update-status', {
        'diet_id': dietId,
        'completed': completed,
      });
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating diet status: $e');
      return false;
    }
  }

  Future<bool> deleteDiet(dynamic dietId) async {
    try {
      final response = await _apiService.post('/health/diets/delete', {
        'diet_id': dietId,
      });
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting diet: $e');
      return false;
    }
  }

  // Exercises
  Future<List<Exercise>> getExercises(String userId) async {
    try {
      final response = await _apiService.get('/health/exercises?userId=$userId');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Exercise.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching exercises: $e');
      return [];
    }
  }

  Future<bool> updateExerciseTime(dynamic exerciseId, String exerciseTime) async {
    try {
      final response = await _apiService.post('/health/exercises/update-time', {
        'exercise_id': exerciseId,
        'exerciseTime': exerciseTime,
      });
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating exercise time: $e');
      return false;
    }
  }

  Future<bool> updateExerciseStatus(dynamic exerciseId, bool completed) async {
    try {
      final response = await _apiService.post('/health/exercises/update-status', {
        'exercise_id': exerciseId,
        'completed': completed,
      });
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating exercise status: $e');
      return false;
    }
  }

  Future<bool> deleteExercise(dynamic exerciseId) async {
    try {
      final response = await _apiService.post('/health/exercises/delete', {
        'exercise_id': exerciseId,
      });
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting exercise: $e');
      return false;
    }
  }

  // Medicines
  Future<List<Medicine>> getMedicines(String userId) async {
    try {
      final response = await _apiService.get('/health/medicines?userId=$userId');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Medicine.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching medicines: $e');
      return [];
    }
  }

  Future<bool> updateMedicineStatus(dynamic medicineId, bool completed) async {
    try {
      final response = await _apiService.post('/health/medicines/update-status', {
        'medicine_id': medicineId,
        'completed': completed,
      });
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating medicine status: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> addMedicine(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.post('/health/medicines/add', data);
      final result = jsonDecode(response.body);
      if (response.statusCode == 201) {
        return {'success': true, 'message': result['message']};
      }
      return {'success': false, 'message': result['details'] ?? result['error'] ?? 'Server error: ${response.statusCode}'};
    } catch (e) {
      print('Error adding medicine: $e');
      return {'success': false, 'message': 'Connection Error: ${e.toString()}'};
    }
  }

  Future<bool> deleteMedicine(dynamic medicineId) async {
    try {
      final response = await _apiService.post('/health/medicines/delete', {
        'medicine_id': medicineId,
      });
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting medicine: $e');
      return false;
    }
  }

  // AI Suggestions
  Future<bool> generateAIPlan(String userId) async {
    try {
      final todayStr = DateTime.now().toIso8601String().split('T')[0];
      final response = await _apiService.post('/health/generate-all', {
        'userId': userId,
        'date': todayStr,
      });
      return response.statusCode == 200;
    } catch (e) {
      print('Error generating AI plan: $e');
      return false;
    }
  }

  // Consolidated Schedule
  Future<List<dynamic>> getTodaySchedule(String userId) async {
    try {
      final response = await _apiService.get('/health/today-schedule?userId=$userId');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      print('Error fetching today schedule: $e');
      return [];
    }
  }
}
