const { getDb } = require('../config/mongo');
const { ObjectId } = require('mongodb');
const { user: userModel, healthProfile: healthProfileModel, securityEvent: securityEventModel } = require('../models');
const logger = require('../services/logger');
const { cleanValue } = require('../services/utils');

function mapProfileToFlutter(profile) {
  if (!profile) return {};
  return {
    phone: profile.phone || null,
    date_of_birth: profile.dateOfBirth || null,
    gender: profile.gender || null,
    country: profile.country || null,
    state: profile.state || null,
    district: profile.district || null,
    blood_group: profile.bloodGroup || null,
    emergency_contact_name: profile.emergencyContactName || null,
    emergency_contact_phone: profile.emergencyContactPhone || null,
    height_cm: profile.height_cm || null,
    weight: profile.weight || null,
    weight_unit: profile.weight_unit || 'kg',
    bmi: profile.bmi || null,
    medical_conditions: profile.medicalConditions || null,
    allergies: profile.allergies || null,
    medications: profile.currentMedications || null,
    last_period_date: profile.lastPeriodDate || null,
    edd: profile.edd || null,
    trimester: profile.trimester || null,
    avg_cycle_length: profile.avgCycleLength || null,
    period_duration: profile.periodDuration || null,
    is_cycle_regular: profile.isCycleRegular || null,
    has_severe_cramps: profile.hasSevereCramps || null,
    pregnancy_risk_factors: profile.pregnancyRiskFactors || null,
    has_thyroid: !!profile.hasThyroid,
    has_gestational_diabetes: !!profile.hasGestationalDiabetes,
    has_hypertension: !!profile.hasHypertension
  };
}

async function getProfile(req, res) {
  const db = getDb();
  const user_id = req.query.user_id || req.query.userId;
  if (!user_id) {
    return res.status(400).json({ error: 'User ID is required.' });
  }

  try {
    const user = await userModel.findById(db, user_id);
    if (!user) {
      return res.status(404).json({ error: 'User not found.' });
    }

    const healthProfile = await healthProfileModel.findByUserId(db, user_id);
    const mappedProfile = mapProfileToFlutter(healthProfile);
    
    // Merge user information with health profile
    const response = {
      ...mappedProfile,
      full_name: user.fullName,
      email: user.email,
      user_phone: user.phone,
      profile_photo: user.profilePhoto,
      user_type: user.userType,
      id: user._id.toString()
    };

    return res.status(200).json(response);
  } catch (error) {
    logger.error('Failed to get profile', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function updateProfile(req, res) {
  const db = getDb();
  const data = req.body;
  const userId = data.userId || data.user_id || data.user_id;

  if (!userId) {
    return res.status(400).json({ error: 'User ID is required.' });
  }

  try {
    const _userId = typeof userId === 'string' ? new ObjectId(userId) : userId;

    // 1. Update user basic info
    const fullName = data.fullName || (data.firstName && data.lastName ? `${data.firstName} ${data.lastName}`.trim() : null);
    const userUpdates = {};
    if (fullName) userUpdates.fullName = fullName;
    if (data.email) userUpdates.email = data.email.trim().toLowerCase();
    if (data.phone) userUpdates.phone = data.phone;

    if (Object.keys(userUpdates).length > 0) {
      await db.collection('users').updateOne({ _id: _userId }, { $set: userUpdates });
    }

    // 2. Update health profile
    const healthUpdates = {
      dateOfBirth: cleanValue(data.dateOfBirth || null),
      bloodGroup: cleanValue(data.blood_group || data.bloodGroup || null),
      country: cleanValue(data.country || null),
      state: cleanValue(data.state || data.addressState || null),
      district: cleanValue(data.district || data.addressCity || null),
      lastPeriodDate: cleanValue(data.lastPeriodDate || data.last_period_date || null),
      edd: cleanValue(data.edd || null),
      trimester: cleanValue(data.trimester || null),
      emergencyContactName: cleanValue(data.emergency_contact_name || data.emergencyContact || null),
      emergencyContactPhone: cleanValue(data.emergency_contact_phone || data.emergencyPhone || null),
      avgCycleLength: cleanValue(data.avgCycleLength || data.avg_cycle_length || null),
      periodDuration: cleanValue(data.periodDuration || data.period_duration || null),
      isCycleRegular: cleanValue(data.isCycleRegular || data.is_cycle_regular || null),
      hasSevereCramps: cleanValue(data.hasSevereCramps || data.has_severe_cramps || null),
      pregnancyRiskFactors: cleanValue(data.pregnancyRiskFactors || data.pregnancy_risk_factors || null),
      hasThyroid: data.hasThyroid === true || data.has_thyroid === true,
      hasGestationalDiabetes: data.hasGestationalDiabetes === true || data.has_gestational_diabetes === true,
      hasHypertension: data.hasHypertension === true || data.has_hypertension === true,
      height_cm: cleanValue(data.height_cm || null),
      weight: cleanValue(data.weight || null),
      bmi: cleanValue(data.bmi || null),
      currentMedications: cleanValue(data.current_medications || data.medications || null),
      medicalConditions: cleanValue(data.medical_conditions || data.conditions || null),
      allergies: cleanValue(data.allergies || null),
      updatedAt: new Date()
    };

    // Remove nulls to avoid overwriting with null if unintentional? 
    // Actually PHP code used null if empty, so we'll stick to that or just prune undefined.
    Object.keys(healthUpdates).forEach(key => healthUpdates[key] === undefined && delete healthUpdates[key]);

    await db.collection('user_health_profiles').updateOne(
      { userId: _userId },
      { $set: healthUpdates },
      { upsert: true }
    );

    // 3. Log security event
    try {
      await securityEventModel.log(db, {
        userId: _userId,
        email: data.email || '',
        eventType: 'profile_update',
        status: 'success',
        ip: req.ip,
        userAgent: req.headers['user-agent']
      });
    } catch (e) {
      // Silently fail
    }

    return res.status(200).json({ message: 'Profile updated successfully.' });
  } catch (error) {
    logger.error('Failed to update profile', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

module.exports = {
  getProfile,
  updateProfile
};
