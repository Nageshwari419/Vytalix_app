class UserProfile {
  final String? phone;
  final String? dateOfBirth;
  final String? gender;
  final String? country;
  final String? state;
  final String? district;
  final String? bloodGroup;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final double? heightCm;
  final double? weight;
  final String weightUnit;
  final double? bmi;
  final String? activityLevel;
  final String? medicalConditions;
  final String? allergies;
  final String? medications;
  final String? smoking;
  final String? alcohol;

  // Specialist fields
  final String? fitnessGoal;
  final String? stressLevel;
  final String? sleepHours;
  final String? workType;
  final String? sports;
  
  // Pregnancy fields
  final String? lastPeriodDate;
  final String? edd;
  final String? trimester;
  final bool? isFirstPregnancy;
  final bool? isHighRiskPregnancy;
  
  // Professional fields
  final String? doctorSpecialty;
  final String? doctorHospital;
  final String? doctorLicenseNumber;
  
  // Chronic Health fields
  final bool? hasThyroid;
  final bool? hasGestationalDiabetes;
  final bool? hasHypertension;

  UserProfile({
    this.phone,
    this.dateOfBirth,
    this.gender,
    this.country,
    this.state,
    this.district,
    this.bloodGroup,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.heightCm,
    this.weight,
    this.weightUnit = 'kg',
    this.bmi,
    this.activityLevel,
    this.medicalConditions,
    this.allergies,
    this.medications,
    this.smoking,
    this.alcohol,
    this.fitnessGoal,
    this.stressLevel,
    this.sleepHours,
    this.workType,
    this.sports,
    this.lastPeriodDate,
    this.edd,
    this.trimester,
    this.isFirstPregnancy,
    this.isHighRiskPregnancy,
    this.doctorSpecialty,
    this.doctorHospital,
    this.doctorLicenseNumber,
    this.hasThyroid,
    this.hasGestationalDiabetes,
    this.hasHypertension,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      phone: json['phone'],
      dateOfBirth: json['date_of_birth'],
      gender: json['gender'],
      country: json['country'],
      state: json['state'],
      district: json['district'],
      bloodGroup: json['blood_group'],
      emergencyContactName: json['emergency_contact_name'],
      emergencyContactPhone: json['emergency_contact_phone'],
      heightCm: json['height_cm'] != null ? double.tryParse(json['height_cm'].toString()) : null,
      weight: json['weight'] != null ? double.tryParse(json['weight'].toString()) : null,
      weightUnit: json['weight_unit'] ?? 'kg',
      bmi: json['bmi'] != null ? double.tryParse(json['bmi'].toString()) : null,
      activityLevel: json['activity_level'],
      medicalConditions: json['medical_conditions'],
      allergies: json['allergies'],
      medications: json['medications'],
      smoking: json['smoking'],
      alcohol: json['alcohol'],
      fitnessGoal: json['fitness_goal'],
      stressLevel: json['stress_level'],
      sleepHours: json['sleep_hours'],
      workType: json['work_type'],
      sports: json['sports'],
      lastPeriodDate: json['last_period_date'],
      edd: json['edd'],
      trimester: json['trimester'],
      isFirstPregnancy: json['is_first_pregnancy'] == true || json['is_first_pregnancy'] == 1,
      isHighRiskPregnancy: json['is_high_risk_pregnancy'] == true || json['is_high_risk_pregnancy'] == 1,
      doctorSpecialty: json['doctor_specialty'],
      doctorHospital: json['doctor_hospital'],
      doctorLicenseNumber: json['doctor_license_number'],
      hasThyroid: json['has_thyroid'] == true || json['has_thyroid'] == 1,
      hasGestationalDiabetes: json['has_gestational_diabetes'] == true || json['has_gestational_diabetes'] == 1,
      hasHypertension: json['has_hypertension'] == true || json['has_hypertension'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'date_of_birth': dateOfBirth,
      'gender': gender,
      'country': country,
      'state': state,
      'district': district,
      'blood_group': bloodGroup,
      'emergency_contact_name': emergencyContactName,
      'emergency_contact_phone': emergencyContactPhone,
      'height_cm': heightCm,
      'weight': weight,
      'weight_unit': weightUnit,
      'bmi': bmi,
      'activity_level': activityLevel,
      'medical_conditions': medicalConditions,
      'allergies': allergies,
      'medications': medications,
      'smoking': smoking,
      'alcohol': alcohol,
      'fitness_goal': fitnessGoal,
      'stress_level': stressLevel,
      'sleep_hours': sleepHours,
      'work_type': workType,
      'sports': sports,
      'last_period_date': lastPeriodDate,
      'edd': edd,
      'trimester': trimester,
      'is_first_pregnancy': isFirstPregnancy,
      'is_high_risk_pregnancy': isHighRiskPregnancy,
      'doctor_specialty': doctorSpecialty,
      'doctor_hospital': doctorHospital,
      'doctor_license_number': doctorLicenseNumber,
      'has_thyroid': hasThyroid,
      'has_gestational_diabetes': hasGestationalDiabetes,
      'has_hypertension': hasHypertension,
    };
  }
}
