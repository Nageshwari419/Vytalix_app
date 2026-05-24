require('dotenv').config();
const { connect, getDb } = require('./src/config/mongo');

async function check() {
  await connect();
  const db = getDb();
  const u = await db.collection('users').findOne({ email: 'melvirahvankazhalan1103@gmail.com' });
  console.log('User Found BY LOWERCASE:', u);
  
  const allUsers = await db.collection('users').find({}).limit(10).toArray();
  console.log('Sample users emails:', allUsers.map(u => u.email));
  process.exit(0);
}

check().catch(console.error);
