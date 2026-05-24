require('dotenv').config();
const { MongoClient, ObjectId } = require('mongodb');

const url = process.env.MONGO_URI;

let dbName = 'carewell';
if (url) {
  try {
    const parts = url.split('/');
    dbName = parts.pop().split('?')[0];
  } catch (e) {
    // ignore
  }
}

async function run() {
  if (!url) {
    console.error('MONGO_URI is not set in .env');
    return;
  }
  
  let client;
  try {
    client = await MongoClient.connect(url);
    const db = client.db(dbName);
    
    const users = await db.collection('users').find({}).toArray();
    if (users.length === 0) {
      console.log('No users found in database to seed notifications for.');
      return;
    }
    
    console.log(`Found ${users.length} users to seed notifications for.`);
    
    let totalInserted = 0;
    
    for (const user of users) {
      const userId = user._id;
      await db.collection('notifications').deleteMany({ user_id: userId });
      
      const notifications = [
        {
          user_id: userId,
          title: 'Snacks Reminder',
          message: 'Time for your afternoon snack: Fruit Salad.',
          type: 'diet',
          read: false,
          createdAt: new Date(Date.now() - 1000 * 60 * 10)
        },
        {
          user_id: userId,
          title: 'Exercise Reminder',
          message: 'Time for your daily 15-min walk.',
          type: 'exercise',
          read: false,
          createdAt: new Date(Date.now() - 1000 * 60 * 30)
        },
        {
          user_id: userId,
          title: 'Medication Reminder',
          message: 'Time to take your Metformin (500mg).',
          type: 'medicine',
          read: true,
          createdAt: new Date(Date.now() - 1000 * 60 * 60)
        }
      ];
      
      const result = await db.collection('notifications').insertMany(notifications);
      totalInserted += result.insertedCount;
    }
    console.log(`Successfully inserted ${totalInserted} notifications across ${users.length} users.`);
  } catch (err) {
    console.error('Error seeding notifications:', err);
  } finally {
    if (client) client.close();
  }
}
run();
