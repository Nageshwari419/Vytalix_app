const cron = require('node-cron');
const { getDb } = require('../config/mongo');
const HealthPlanGenerator = require('./HealthPlanGenerator');
const logger = require('./logger');

function init() {
  // Run at 12:00 AM every night ('0 0 * * *')
  cron.schedule('0 0 * * *', async () => {
    logger.info('Cron: Starting daily health plan generation for all users...');
    const db = getDb();
    try {
      const users = await db.collection('users').find({}).toArray();
      logger.info(`Cron: Found ${users.length} users to process.`);

      for (const user of users) {
        const userId = user._id;
        const userType = user.user_type || user.userType || 'youngster';
        const language = user.language || 'en';

        try {
          const generator = new HealthPlanGenerator(db, userId, userType, language);
          await generator.generateAll();
          logger.info(`Cron: Generated plan for user ${userId} (${user.fullName || 'User'})`);
        } catch (err) {
          logger.error(`Cron: Plan Generation Failed for user ${userId}`, { error: err.message });
        }
      }
      logger.info('Cron: Daily health plan generation completed successfully.');
    } catch (error) {
      logger.error('Cron: Failed to fetch users', { error: error.message });
    }
  });
  
  logger.info('Cron: Daily scheduler initialized at 12:00 AM interval.');
}

module.exports = { init };
