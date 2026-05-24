const { MongoClient } = require('mongodb');
const uri = process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/vytalix';

async function main() {
  const client = new MongoClient(uri);
  try {
    await client.connect();
    const db = client.db('vytalix');
    
    // Clear ALL current schedule lists to force a clean slate for 'AI Suggest'
    const dRes = await db.collection('diets').deleteMany({});
    const eRes = await db.collection('exercises').deleteMany({});
    
    console.log(`Deleted ${dRes.deletedCount} diets and ${eRes.deletedCount} exercises to clear duplicates.`);
  } catch (err) {
    console.error('Cleanup Error:', err);
  } finally {
    await client.close();
  }
}
main();
