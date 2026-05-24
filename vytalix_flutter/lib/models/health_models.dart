class Diet {
  final dynamic id;
  final String mealType;
  final String? planTitle;
  final String foodItems;
  final String? mealTime;
  final bool completed;
  final int calories;
  final String protein;
  final String? date;

  Diet({
    this.id,
    required this.mealType,
    this.planTitle,
    required this.foodItems,
    this.mealTime,
    this.completed = false,
    this.calories = 0,
    this.protein = 'N/A',
    this.date,
  });

  factory Diet.fromJson(Map<String, dynamic> json) {
    return Diet(
      id: json['_id'] ?? json['diet_id'],
      mealType: json['meal_type'] ?? 'Unknown',
      planTitle: json['plan_title'],
      foodItems: json['food_items'] ?? 'No items listed',
      mealTime: json['meal_time'],
      completed: json['completed'] == 1 || json['completed'] == true,
      calories: (json['calories'] is num) ? (json['calories'] as num).toInt() : 0,
      protein: json['protein'] ?? 'N/A',
      date: json['date'],
    );
  }
}

class Exercise {
  final dynamic id;
  final String exerciseName;
  final String? description;
  final String? duration;
  final String? intensity;
  final int? calories;
  final String? videoUrl;
  final bool completed;
  final String? exerciseTime;
  final String? date;

  Exercise({
    this.id,
    required this.exerciseName,
    this.description,
    this.duration,
    this.intensity,
    this.calories,
    this.videoUrl,
    this.completed = false,
    this.exerciseTime,
    this.date,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['_id'] ?? json['exercise_id'],
      exerciseName: json['exercise_name'] ?? 'Unknown',
      description: json['description'],
      duration: json['duration'],
      intensity: json['intensity'],
      calories: (json['calories'] is num) ? (json['calories'] as num).toInt() : 0,
      videoUrl: json['video_url'],
      completed: json['completed'] == 1 || json['completed'] == true,
      exerciseTime: json['exercise_time'],
      date: json['date'],
    );
  }
}

class Medicine {
  final dynamic id;
  final String medicineName;
  final String? dosage;
  final String? reminderTime;
  final String? reminderDate;
  final bool completed;

  Medicine({
    this.id,
    required this.medicineName,
    this.dosage,
    this.reminderTime,
    this.reminderDate,
    this.completed = false,
  });

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['_id'] ?? json['medicine_id'],
      medicineName: json['medicine_name'] ?? 'Unknown',
      dosage: json['dosage'],
      reminderTime: json['reminder_time'],
      reminderDate: json['reminder_date'],
      completed: json['completed'] == 1 || json['completed'] == true,
    );
  }
}

class HealthLog {
  final String title;
  final String value;
  final dynamic icon; // Can be IconData or String (for emoji/image)
  final dynamic color; // Can be Color or null
  final DateTime timestamp;

  HealthLog({
    required this.title,
    required this.value,
    required this.icon,
    this.color,
    required this.timestamp,
  });
}
