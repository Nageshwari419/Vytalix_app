const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const { getDb } = require('../config/mongo');
const HealthPlanGenerator = require('../services/HealthPlanGenerator');
const logger = require('../services/logger');
const { cleanValue, normalizeEmail, truthyBoolean } = require('../services/utils');
const { user: userModel, healthProfile: healthProfileModel, securityEvent: securityEventModel } = require('../models');

async function logSecurityEvent(db, event) {
  try {
    await securityEventModel.log(db, event);
  } catch (error) {
    logger.error('Failed to log security event', { error: error.message });
  }
}

function buildUserPayload(user) {
  if (!user) return null;
  const { password, ...rest } = user;
  return {
    id: user._id.toString(),
    full_name: user.fullName,
    email: user.email,
    user_type: user.userType,
    email_verified: user.emailVerified || false,
    profile_photo: user.profilePhoto || null,
    language: user.language || 'en',
    age: user.age || null,
    phone: user.phone || null,
    created_at: user.createdAt
  };
}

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
    is_first_pregnancy: profile.isFirstPregnancy || false,
    is_high_risk_pregnancy: profile.isHighRiskPregnancy || false
  };
}

async function login(req, res) {
  const db = getDb();
  const { email, password } = req.body;
  if (!email || !password) {
    return res.status(400).json({ error: 'Incomplete login data.' });
  }

  const normalizedEmail = normalizeEmail(email);
  const user = await userModel.findByEmail(db, normalizedEmail);
  if (!user) {
    await logSecurityEvent(db, {
      email: normalizedEmail,
      eventType: 'login_failure',
      status: 'critical',
      ip: req.ip,
      userAgent: req.headers['user-agent']
    });
    return res.status(401).json({ error: 'Invalid email/password' });
  }

  logger.info(`Login attempt for: ${normalizedEmail}`);
  const passwordMatches = await bcrypt.compare(password, user.password);
  
  if (!passwordMatches) {
    logger.warn(`Password mismatch for: ${normalizedEmail}`);
    await logSecurityEvent(db, {
      userId: user._id,
      email: normalizedEmail,
      eventType: 'login_failure',
      status: 'warning',
      ip: req.ip,
      userAgent: req.headers['user-agent']
    });
    return res.status(401).json({ error: 'Invalid email/password' });
  }

  const otp = Math.floor(1000 + Math.random() * 9000).toString();
  await db.collection('otps').deleteMany({ email: normalizedEmail });
  await db.collection('otps').insertOne({
    email: normalizedEmail,
    otp: otp,
    createdAt: new Date()
  });

  const { getTransporter } = require('../services/emailService');
  try {
    const mailTransporter = await getTransporter();
    const mailOptions = {
      from: '"Vytalix Support" <support@vytalix.com>',
      to: normalizedEmail,
      subject: 'Vytalix - Two-Step Verification Login',
      text: `Your Login Verification Code is: ${otp}. It expires in 5 minutes.`,
      html: `<b>Your Login Verification Code is: <h2>${otp}</h2></b><p>It expires in 5 minutes.</p>`
    };
    const info = await mailTransporter.sendMail(mailOptions);
    if (info.messageId && mailTransporter.options.host === "smtp.ethereal.email") {
      const nodemailer = require('nodemailer');
      const previewUrl = nodemailer.getTestMessageUrl(info);
      console.log(`\n🔑 [2FA Login] -------------------`);
      console.log(`📧 Email: ${normalizedEmail}`);
      console.log(`🔢 Code:  ${otp}`);
      console.log(`🔗 Preview URL: ${previewUrl}`);
      console.log(`----------------------------------\n`);
    }
  } catch (err) {
    logger.error('Failed to send 2FA OTP email', { error: err.message });
  }

  return res.status(200).json({
    success: true,
    twoStepRequired: true,
    email: normalizedEmail,
    message: 'Two-step verification required. OTP sent to email.'
  });
}

async function verifyLogin(req, res) {
  const db = getDb();
  const { email, otp } = req.body;
  if (!email || !otp) {
    return res.status(400).json({ error: 'Email and OTP are required.' });
  }

  const { normalizeEmail } = require('../services/utils');
  const normalizedEmail = normalizeEmail(email);
  
  const record = await db.collection('otps').findOne({
    email: normalizedEmail,
    otp: otp.toString()
  });

  if (!record) {
    return res.status(400).json({ error: 'Invalid or expired OTP.' });
  }

  await db.collection('otps').deleteOne({ _id: record._id });

  const user = await userModel.findByEmail(db, normalizedEmail);
  if (!user) {
    return res.status(404).json({ error: 'User not found.' });
  }

  const payload = buildUserPayload(user);
  const profile = await healthProfileModel.findByUserId(db, user._id);
  const mappedProfile = mapProfileToFlutter(profile);

  const jwt = require('jsonwebtoken');
  const token = jwt.sign(
    { userId: user._id, email: normalizedEmail, userType: user.userType },
    process.env.JWT_SECRET || 'change-me',
    { expiresIn: '7d' }
  );

  await logSecurityEvent(db, {
    userId: user._id,
    email: normalizedEmail,
    eventType: 'login_success',
    status: 'success',
    ip: req.ip,
    userAgent: req.headers['user-agent']
  });

  return res.status(200).json({
    success: true,
    message: 'Login successful.',
    user: payload,
    profile: mappedProfile,
    token
  });
}

async function register(req, res) {
  const db = getDb();
  const data = req.body;
  if (!data || !data.email || !data.password) {
    return res.status(400).json({ error: 'Email and password are required.' });
  }

  const email = normalizeEmail(data.email);
  const existingUser = await userModel.findByEmail(db, email);
  if (existingUser) {
    return res.status(409).json({ error: 'Email already exists.' });
  }

  const hashedPassword = await bcrypt.hash(data.password, 12);
  const userRecord = {
    fullName: data.full_name || data.fullName || '',
    email,
    password: hashedPassword,
    phone: cleanValue(data.phone || data.phoneNumber || null),
    age: cleanValue(data.age || null),
    userType: data.user_type || 'youngster',
    profilePhoto: cleanValue(data.profile_photo || null),
    language: 'en',
    emailVerified: false,
    createdAt: new Date()
  };

  const insertedId = await userModel.create(db, userRecord);

  const conditionsText = (data.medical_conditions || data.conditions || '').toString().toLowerCase();
  const healthProfile = {
    userId: insertedId,
    dateOfBirth: cleanValue(data.dateOfBirth || data.dob || null),
    gender: cleanValue(data.gender || null),
    bloodGroup: cleanValue(data.blood_group || data.bloodGroup || null),
    height_cm: cleanValue(data.height_cm || data.height || data.heightCm || null),
    weight: cleanValue(data.weight || null),
    weight_unit: cleanValue(data.weight_unit || data.weightUnit || 'kg'),
    bmi: cleanValue(data.bmi || null),
    medicalConditions: cleanValue(data.medical_conditions || data.conditions || null),
    allergies: cleanValue(data.allergies || null),
    currentMedications: cleanValue(data.current_medications || data.medications || null),
    emergencyContactName: cleanValue(data.emergency_contact_name || data.emergency_name || data.emergencyContact || null),
    emergencyContactPhone: cleanValue(data.emergency_contact_phone || data.emergency_phone || data.emergencyPhone || null),
    country: cleanValue(data.country || null),
    state: cleanValue(data.state || null),
    district: cleanValue(data.district || null),
    lastPeriodDate: cleanValue(data.last_period_date || data.lastPeriodDate || null),
    trimester: cleanValue(data.trimester || null),
    edd: cleanValue(data.edd || null),
    isFirstPregnancy: truthyBoolean(data.is_first_pregnancy || data.isFirstPregnancy || (data.is_first_pregnancy === 'Yes')),
    isHighRiskPregnancy: truthyBoolean(data.is_high_risk || data.isHighRisk || (data.is_high_risk === 'Yes')),
    pregnancyRiskFactors: cleanValue(data.pregnancy_risk_factors || data.pregnancyRiskFactors || null),
    hasThyroid: truthyBoolean(data.hasThyroid) || conditionsText.includes('thyroid'),
    hasGestationalDiabetes: truthyBoolean(data.hasGestationalDiabetes) || conditionsText.includes('diabetes'),
    hasHypertension: truthyBoolean(data.hasHypertension) || conditionsText.includes('hypertension'),
    fitnessGoal: cleanValue(data.fitness_goal || null),
    workType: cleanValue(data.work_type || null),
    sleepHours: cleanValue(data.sleep_hours || null),
    stressLevel: cleanValue(data.stress_level || null),
    physicalActivities: cleanValue(data.physical_activities || null),
    specialty: cleanValue(data.specialty || null),
    hospitalName: cleanValue(data.hospital_name || data.hospitalName || null),
    medicalRecords: cleanValue(data.medical_records || null),
    createdAt: new Date()
  };

  await healthProfileModel.insert(db, healthProfile);
  const generator = new HealthPlanGenerator(db, insertedId, data.user_type || 'youngster', 'en');
  // Generate plans in the background to respond immediately
  generator.generateAll().catch(err => logger.error('Background health plan generation failed', { error: err.message }));

  await logSecurityEvent(db, {
    userId: insertedId,
    email,
    eventType: 'registration_success',
    status: 'success',
    ip: req.ip,
    userAgent: req.headers['user-agent']
  });

  return res.status(200).json({ success: true, message: 'User registered successfully.', userId: insertedId });
}

async function forgotPassword(req, res) {
  const db = getDb();
  const { email } = req.body;
  if (!email) {
    return res.status(400).json({ error: 'Email is required.' });
  }

  const normalizedEmail = normalizeEmail(email);
  const user = await userModel.findByEmail(db, normalizedEmail);
  
  if (!user) {
    return res.status(404).json({ error: 'User with this email not found.' });
  }

  return res.status(200).json({ 
    success: true, 
    message: 'Email verified. Please set your new password.' 
  });
}

async function resetPassword(req, res) {
  const db = getDb();
  const { email, newPassword } = req.body;
  if (!email || !newPassword) {
    return res.status(400).json({ error: 'Email and new password are required.' });
  }

  const normalizedEmail = normalizeEmail(email);
  const user = await userModel.findByEmail(db, normalizedEmail);
  if (!user) {
    return res.status(404).json({ error: 'User not found.' });
  }

  logger.info(`Resetting password for: ${normalizedEmail}`);
  const hashedPassword = await bcrypt.hash(newPassword, 12);
  logger.info(`New hash generated for ${normalizedEmail}: ${hashedPassword.substring(0, 10)}...`);
  
  logger.info(`Updating password for user: ${normalizedEmail}`);
  const updateResult = await db.collection('users').updateOne(
    { _id: user._id },
    { $set: { password: hashedPassword, updatedAt: new Date() } }
  );

  if (updateResult.modifiedCount === 0) {
    logger.warn(`No document updated for ${normalizedEmail}`);
  } else {
    logger.info(`Password updated successfully for ${normalizedEmail}`);
  }

  await logSecurityEvent(db, {
    userId: user._id,
    email: normalizedEmail,
    eventType: 'password_reset',
    status: 'success',
    ip: req.ip,
    userAgent: req.headers['user-agent']
  });

  return res.status(200).json({ success: true, message: 'Password has been reset successfully.' });
}

module.exports = { login, verifyLogin, register, forgotPassword, resetPassword };
