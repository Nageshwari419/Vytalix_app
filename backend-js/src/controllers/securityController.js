const { getDb } = require('../config/mongo');
const { ObjectId } = require('mongodb');
const { user: userModel, healthProfile: healthProfileModel, securityEvent: securityEventModel } = require('../models');
const logger = require('../services/logger');

async function getSecurityEvents(req, res) {
  const db = getDb();
  const userId = req.query.user_id || req.query.userId;

  if (!userId) {
    return res.status(400).json({ error: 'User ID is required.' });
  }

  try {
    const events = await securityEventModel.findRecentByUserId(db, userId, 10);
    return res.status(200).json({ success: true, events });
  } catch (error) {
    logger.error('Failed to get security events', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function getProtectionStatus(req, res) {
  const db = getDb();
  const userId = req.query.user_id || req.query.userId;

  if (!userId) {
    return res.status(400).json({ error: 'User ID is required.' });
  }

  try {
    const user = await userModel.findById(db, userId);
    if (!user) {
      return res.status(404).json({ error: 'User not found.' });
    }

    const healthProfile = await healthProfileModel.findByUserId(db, userId);
    const events = await securityEventModel.findRecentByUserId(db, userId, 1);

    let score = 20; // Base score for having an account
    const checks = {
      emailVerified: !!user.emailVerified,
      profileCompleted: !!(healthProfile && healthProfile.bloodGroup && healthProfile.country),
      hasActivity: events.length > 0,
      hasPhone: !!user.phone,
      phoneVerified: !!user.phoneVerified
    };

    if (checks.emailVerified) score += 20;
    if (checks.profileCompleted) score += 20;
    if (checks.hasActivity) score += 20;
    if (checks.phoneVerified) score += 20;

    let level = 'Low';
    if (score >= 80) level = 'Good';
    else if (score >= 60) level = 'Fair';
    else if (score >= 40) level = 'Weak';

    return res.status(200).json({
      success: true,
      score,
      level,
      checks,
      message: `Your security health is ${level.toLowerCase()}.`
    });
  } catch (error) {
    logger.error('Failed to get protection status', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function revokeEventStatus(req, res) {
  const db = getDb();
  const { id } = req.params;

  if (!id) {
    return res.status(400).json({ error: 'Event ID is required.' });
  }

  try {
    const result = await securityEventModel.updateStatus(db, id, 'revoked');
    if (result.matchedCount === 0) {
      return res.status(404).json({ error: 'Security event not found.' });
    }
    return res.status(200).json({ success: true, message: 'Session revoked successfully.' });
  } catch (error) {
    logger.error('Failed to revoke security event', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

module.exports = {
  getSecurityEvents,
  getProtectionStatus,
  revokeEventStatus
};
