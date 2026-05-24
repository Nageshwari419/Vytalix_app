const { MongoClient } = require('mongodb');

async function run() {
  const url = 'mongodb+srv://nageshwari:test@cluster0.bhazzh3.mongodb.net/vytalix?retryWrites=true&w=majority&appName=Cluster0';
  const client = new MongoClient(url);

  try {
    await client.connect();
    const db = client.db('vytalix');
    
    console.log("Connected to DB, fetching last 3 users");
    const users = await db.collection('users').find().sort({ _id: -1 }).limit(3).toArray();
    
    for (const u of users) {
      console.log(`\nUser: ${u.fullName} (${u.email}) - id: ${u._id}`);
      const profile = await db.collection('user_health_profiles').findOne({ userId: u._id });
      if (profile) {
        console.log(`Profile found: currentMedications = "${profile.currentMedications}"`);
        console.log(`medicalConditions = "${profile.medicalConditions}"`);
      } else {
        console.log("No profile found.");
      }
    }
  } catch (err) {
    console.error("Connect Error:", err);
  } finally {
    await client.close();
  }
}

run();
