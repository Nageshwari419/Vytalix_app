const { MongoClient } = require('mongodb');

console.log("Script Started Executing...");

async function run() {
  const url = process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/vytalix';
  const client = new MongoClient(url);

  try {
    await client.connect();
    const db = client.db('vytalix');
    
    const count = await db.collection('users').countDocuments({});
    const types = await db.collection('users').aggregate([
      { $group: { _id: "$userType", count: { $sum: 1 } } }
    ]).toArray();

    console.log(`\nTotal Users: ${count}`);
    console.log(`\nBreakdown by Type:`);
    types.forEach(t => {
      console.log(`- ${t._id || 'Unknown'}: ${t.count}`);
    });

  } catch (err) {
    console.error(err);
  } finally {
    await client.close();
  }
}

run();
