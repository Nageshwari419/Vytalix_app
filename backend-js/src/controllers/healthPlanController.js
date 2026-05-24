const { getDb } = require('../config/mongo');
const HealthPlanGenerator = require('../services/HealthPlanGenerator');
const logger = require('../services/logger');

async function generatePlan(req, res) {
  const db = getDb();
  const userId = req.body.userId || req.body.user_id;
  const userType = req.body.userType || req.body.user_type || 'youngster';
  const language = req.body.language || 'en';
  const date = req.body.date; // Extract date passed from app

  if (!userId) {
    return res.status(400).json({ error: 'User ID is required.' });
  }

  try {
    const generator = new HealthPlanGenerator(db, userId, userType, language, date);
    const plan = await generator.generateAll();
    
    return res.status(200).json({
      success: true,
      message: 'Health plan generated successfully',
      plan: plan
    });
  } catch (error) {
    logger.error('Manual Health Plan Generation Failed', { userId, error: error.message });
    return res.status(500).json({ error: 'Failed to generate health plan' });
  }
}

module.exports = {
  generatePlan
};
