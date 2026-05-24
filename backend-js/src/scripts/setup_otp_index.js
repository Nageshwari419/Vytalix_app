const { connect, getDb } = require('../config/mongo');
const path = require('path');
require('dotenv').config({ path: path.resolve(__dirname, '../../.env') });

async function setup() {
  try {
    await connect();
    const db = getDb();
    console.log("Creating TTL Index for 'otps' collection...");
    await db.collection('otps').createIndex(
      { "createdAt": 1 },
      { expireAfterSeconds: 300 } // 300 seconds = 5 minutes
    );
    console.log("✅ TTL Index created successfully!");
    process.exit(0);
  } catch (error) {
    console.error("❌ Failed to create Index:", error.message);
    process.exit(1);
  }
}

setup();
