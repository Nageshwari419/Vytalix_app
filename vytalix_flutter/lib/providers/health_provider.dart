import 'package:flutter/material.dart';
import '../models/health_models.dart';
import '../services/health_service.dart';

import 'dart:io';

class HealthProvider with ChangeNotifier {
  final HealthService _healthService = HealthService();
  
  List<Diet> _diets = [];
  List<Exercise> _exercises = [];
  List<Medicine> _medicines = [];
  List<HealthLog> _logs = [];
  
  bool _isLoading = false;

  List<Diet> get diets => _diets;
  List<Exercise> get exercises => _exercises;
  List<Medicine> get medicines => _medicines;
  List<HealthLog> get logs => _logs;
  bool get isLoading => _isLoading;

  Future<void> fetchHealthData(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        _healthService.getDiets(userId),
        _healthService.getExercises(userId),
        _healthService.getMedicines(userId),
      ]);

      _diets = results[0] as List<Diet>;
      _exercises = results[1] as List<Exercise>;
      _medicines = results[2] as List<Medicine>;
    } catch (e) {
      print('Error fetching health data: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateDietStatus(dynamic dietId, bool completed) async {
    final success = await _healthService.updateDietStatus(dietId, completed);
    if (success) {
      final index = _diets.indexWhere((d) => d.id == dietId);
      if (index != -1) {
        _diets[index] = Diet(
          id: _diets[index].id,
          mealType: _diets[index].mealType,
          foodItems: _diets[index].foodItems,
          mealTime: _diets[index].mealTime,
          completed: completed,
          calories: _diets[index].calories,
          protein: _diets[index].protein,
          date: _diets[index].date,
        );
        notifyListeners();
      }
    }
  }

  Future<void> deleteDiet(dynamic dietId) async {
    final success = await _healthService.deleteDiet(dietId);
    if (success) {
      _diets.removeWhere((d) => d.id == dietId);
      notifyListeners();
    }
  }

  Future<void> updateExerciseStatus(dynamic exerciseId, bool completed) async {
    final success = await _healthService.updateExerciseStatus(exerciseId, completed);
    if (success) {
      final index = _exercises.indexWhere((e) => e.id == exerciseId);
      if (index != -1) {
        _exercises[index] = Exercise(
          id: _exercises[index].id,
          exerciseName: _exercises[index].exerciseName,
          description: _exercises[index].description,
          duration: _exercises[index].duration,
          intensity: _exercises[index].intensity,
          calories: _exercises[index].calories,
          videoUrl: _exercises[index].videoUrl,
          completed: completed,
          exerciseTime: _exercises[index].exerciseTime,
          date: _exercises[index].date,
        );
        notifyListeners();
      }
    }
  }

  Future<void> updateExerciseTime(dynamic exerciseId, String exerciseTime) async {
    final success = await _healthService.updateExerciseTime(exerciseId, exerciseTime);
    if (success) {
      final index = _exercises.indexWhere((e) => e.id == exerciseId);
      if (index != -1) {
        _exercises[index] = Exercise(
          id: _exercises[index].id,
          exerciseName: _exercises[index].exerciseName,
          description: _exercises[index].description,
          duration: _exercises[index].duration,
          intensity: _exercises[index].intensity,
          calories: _exercises[index].calories,
          videoUrl: _exercises[index].videoUrl,
          completed: _exercises[index].completed,
          exerciseTime: exerciseTime,
          date: _exercises[index].date,
        );
        notifyListeners();
      }
    }
  }

  Future<void> deleteExercise(dynamic exerciseId) async {
    final success = await _healthService.deleteExercise(exerciseId);
    if (success) {
      _exercises.removeWhere((e) => e.id == exerciseId);
      notifyListeners();
    }
  }

  Future<void> updateMedicineStatus(dynamic medicineId, bool completed) async {
    try {
      final success = await _healthService.updateMedicineStatus(medicineId, completed);
      if (success) {
        final index = _medicines.indexWhere((m) => m.id == medicineId);
        if (index != -1) {
          _medicines[index] = Medicine(
            id: _medicines[index].id,
            medicineName: _medicines[index].medicineName,
            dosage: _medicines[index].dosage,
            reminderTime: _medicines[index].reminderTime,
            reminderDate: _medicines[index].reminderDate,
            completed: completed,
          );
          notifyListeners();
        }
      }
    } catch (e) {
      print('Exception inside updateMedicineStatus: $e');
    }
  }

  Future<Map<String, dynamic>> addMedicine(Map<String, dynamic> data) async {
    final result = await _healthService.addMedicine(data);
    if (result['success'] == true) {
      if (data['user_id'] != null) {
        await fetchHealthData(data['user_id'].toString());
      }
    }
    return result;
  }

  Future<void> deleteMedicine(dynamic medicineId) async {
    final success = await _healthService.deleteMedicine(medicineId);
    if (success) {
      _medicines.removeWhere((m) => m.id == medicineId);
      notifyListeners();
    }
  }

  Future<void> generateAIPlan(String userId) async {
    _isLoading = true;
    notifyListeners();

    final success = await _healthService.generateAIPlan(userId);
    if (success) {
      await fetchHealthData(userId);
    }

    _isLoading = false;
    notifyListeners();
  }

  void addLog(HealthLog log) {
    _logs.insert(0, log); // Newest first
    notifyListeners();
  }
}
