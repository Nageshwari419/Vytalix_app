const { MongoClient } = require('mongodb');
const logger = require('../services/logger');

const uri = process.env.MONGO_URI;
let client;
let db;

async function connect() {
  if (!uri) {
    throw new Error('MONGO_URI is not configured.');
  }

  if (client && db) {
    return db;
  }

  client = new MongoClient(uri);

  await client.connect();
  db = client.db();
  logger.info('MongoDB connection established.');

  // Auto-initialize collections if they don't exist
  try {
    const collections = [
      'medicines', 'diets', 'exercises', 'hospital_visits',
      'caregiver_assignments', 'health_readings', 'caregiver_activity', 'symptoms'
    ];
    const existingCollections = await db.listCollections().toArray();
    const existingNames = existingCollections.map(c => c.name);

    for (const name of collections) {
      if (!existingNames.includes(name)) {
        await db.createCollection(name);
        // Insert a placeholder to guarantee visibility in Atlas UI
        await db.collection(name).insertOne({ 
          _isPlaceholder: true, 
          createdAt: new Date(),
          note: 'System auto-generated collection'
        });
        logger.info(`Created collection: ${name}`);
      }
    }
  } catch (err) {
    logger.error('Failed to auto-initialize collections', { error: err.message });
  }

  return db;
}

function getDb() {
  if (!db) {
    throw new Error('MongoDB is not connected yet.');
  }
  return db;
}

module.exports = {
  connect,
  getDb
};
