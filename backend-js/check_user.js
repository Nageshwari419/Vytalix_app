require('dotenv').config();
const { MongoClient } = require('mongodb');
const fs = require('fs');

async function checkUser() {
  const uri = process.env.MONGO_URI;
  let log = 'Connecting to MongoDB...\n';
  const client = new MongoClient(uri);
  try {
    await client.connect();
    log += 'Connected successfully\n';
    const db = client.db();
    const users = db.collection('users');
    
    log += 'Searching for all users matching "nagesh"...\n';
    const allUsers = await users.find({ email: /nagesh/i }).toArray();
    
    log += `Found ${allUsers.length} users:\n`;
    allUsers.forEach(u => {
      log += JSON.stringify({
        email: u.email,
        updatedAt: u.updatedAt,
        createdAt: u.createdAt,
        passwordHashSnippet: typeof u.password === 'string' ? u.password.substring(0, 15) + '...' : 'INVALID'
      }, null, 2) + '\n';
    });
  } catch (err) {
    log += `Error: ${err.message}\n`;
  } finally {
    await client.close();
    fs.writeFileSync('debug_out.txt', log);
    console.log('Results written to debug_out.txt');
  }
}

checkUser().catch(err => {
  fs.writeFileSync('debug_out.txt', 'Fatal error: ' + err.message);
});
