require('dotenv').config();
const { MongoClient } = require('mongodb');
const fs = require('fs');

const uri = process.env.MONGO_URI;
const dbName = 'vytalix';

const collections = [
  'users',
  'user_health_profiles',
  'health_plans',
  'security_events',
  'medicines',
  'diets',
  'exercises',
  'hospital_visits',
  'caregiver_assignments',
  'health_readings',
  'caregiver_activity',
  'symptoms'
];

async function initCollections() {
  const results = {
    startTime: new Date().toISOString(),
    steps: []
  };

  if (!uri) {
    results.error = 'MONGO_URI is not defined';
    fs.writeFileSync('src/scripts/init_db_result.json', JSON.stringify(results, null, 2));
    process.exit(1);
  }

  const client = new MongoClient(uri);

  try {
    await client.connect();
    results.steps.push('Connected to MongoDB Atlas');
    
    const db = client.db(dbName);
    
    for (const collectionName of collections) {
      const collection = db.collection(collectionName);
      
      // Insert a placeholder to ensure the collection exists and is visible
      const exists = await db.listCollections({ name: collectionName }).hasNext();
      
      if (!exists) {
        results.steps.push(`Creating collection: ${collectionName}`);
        await db.createCollection(collectionName);
      }
      
      // Check if it's empty
      const count = await collection.countDocuments();
      if (count === 0) {
        results.steps.push(`Inserting placeholder in: ${collectionName}`);
        await collection.insertOne({ 
          _isPlaceholder: true, 
          description: 'Auto-generated collection',
          createdAt: new Date()
        });
      } else {
        results.steps.push(`Collection ${collectionName} already has ${count} documents`);
      }
    }
    
    results.status = 'Success';
    results.endTime = new Date().toISOString();
  } catch (error) {
    results.status = 'Error';
    results.error = error.message;
  } finally {
    await client.close();
    fs.writeFileSync('src/scripts/init_db_result.json', JSON.stringify(results, null, 2));
  }
}

initCollections();
