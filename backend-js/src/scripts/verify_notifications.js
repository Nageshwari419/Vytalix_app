require('dotenv').config();
const { MongoClient } = require('mongodb');
const fs = require('fs');
const path = require('path');

const url = process.env.MONGO_URI;

let dbName = 'carewell';
if (url) {
  try {
    const parts = url.split('/');
    dbName = parts.pop().split('?')[0];
  } catch (e) {}
}

const outputPath = path.join(__dirname, '..', '..', 'verify_output.txt');

async function run() {
  let output = 'Verification Status: \n';
  fs.writeFileSync(outputPath, 'Started...\n'); // Immediate write to prove execution
  
  try {
    if (!url) {
      output += 'MONGO_URI is not set in .env\n';
    } else {
      const client = await MongoClient.connect(url);
      const db = client.db(dbName);
      const count = await db.collection('notifications').countDocuments();
      output += `Total notifications in database: ${count}\n`;
      const sample = await db.collection('notifications').findOne({});
      if (sample) {
        output += `Sample Title: ${sample.title}\n`;
        output += `Sample Type: ${sample.type}\n`;
      } else {
        output += 'No notifications found.\n';
      }
      await client.close();
    }
  } catch (err) {
    output += `Error verifying: ${err.message}\n`;
  }
  fs.appendFileSync(outputPath, output);
  console.log('Verification output written to file.');
}
run();
