const { MongoClient } = require('mongodb');
const uri = process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/vytalix';

async function main() {
  const client = new MongoClient(uri);
  try {
    await client.connect();
    const db = client.db('vytalix');
    
    // Read first user
    const user = await db.collection('users').findOne({});
    const health = await db.collection('user_health_profiles').findOne({ userId: user?._id });
    
    console.log('--- USER DOCUMENT ---');
    console.log(JSON.stringify(user, null, 2));
    console.log('--- HEALTH PROFILE ---');
    console.log(JSON.stringify(health, null, 2));
  } catch (err) {
    console.error('Error:', err);
  } finally {
    await client.close();
  }
}
main();
