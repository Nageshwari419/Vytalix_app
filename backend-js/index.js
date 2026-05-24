const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '.env') });
const app = require('./src/app');
const { connect } = require('./src/config/mongo');
const logger = require('./src/services/logger');
const cronService = require('./src/services/cronService');

const PORT = process.env.PORT || 4000;

async function start() {
  try {
    await connect();
    app.listen(PORT, () => {
      logger.info('Backend started', { port: PORT });
      cronService.init(); // Start the daily updates scheduler
    });
  } catch (error) {
    logger.error('Backend failed to start', { error: error.message });
    process.exit(1);
  }
}

start();
