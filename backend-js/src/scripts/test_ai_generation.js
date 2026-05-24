const { MongoClient, ObjectId } = require('mongodb');
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../../.env') });

const HealthPlanGenerator = require('../services/HealthPlanGenerator');
const aiService = require('../services/AIService');

async function test() {
  const client = new MongoClient(process.env.MONGO_URI);
  try {
    await client.connect();
    const db = client.db('vytalix');
    
    // Find a user with some location data if possible, or any user
    const user = await db.collection('users').findOne({});
    
    if (!user) {
      console.log("❌ No users found in database.");
      return;
    }
    
    console.log("\n--- 👤 USER DATA ---");
    console.log("ID:", user._id);
    console.log("Email:", user.email || 'N/A');
    console.log("Location (User):", user.country, "|", user.state, "|", user.district);
    
    // Check health profile
    const healthProfile = await db.collection('user_health_profiles').findOne({ userId: user._id });
    console.log("\n--- 🏥 HEALTH PROFILE ---");
    if (healthProfile) {
      console.log("Medical Conditions:", healthProfile.medicalConditions || 'None');
      console.log("Allergies:", healthProfile.allergies || 'None');
      console.log("Medications:", healthProfile.currentMedications || 'None');
    } else {
      console.log("No health profile found.");
    }

    const generator = new HealthPlanGenerator(db, user._id, 'youngster', 'en');
    const profile = await generator.getCompleteProfile();
    
    // 🧪 FORCIBLY INJECT LOCATION DATA FOR TESTING REGIONAL PLAN
    profile.country = 'India';
    profile.state = 'Tamil Nadu';
    console.log("Injected Location for Test: India, Tamil Nadu");
    
    console.log("\n--- 🧠 CALLING AI ---");
    const aiPlan = await aiService.generateHealthPlan(profile, 'en');
    
    if (aiPlan) {
      console.log("✅ AI Plan Generated Successfully!");
      console.log(JSON.stringify(aiPlan, null, 2));
    } else {
      console.log("❌ AI Generation Returned NULL.");
      console.log("Checking if there are any specific error logs or if it timed out.");
    }
    
  } catch (err) {
    console.error("🚨 Test Error:", err);
  } finally {
    await client.close();
  }
}

test();
