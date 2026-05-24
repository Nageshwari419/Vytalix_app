const axios = require('axios');
require('dotenv').config({ path: 'd:\\E\\MobileApplication\\Project\\backend-js\\.env' });

const apiKey = process.env.GEMINI_API_KEY;

const url = 'https://generativelanguage.googleapis.com/v1/models/gemini-1.5-flash:generateContent';

async function test() {
  console.log("Using API Key:", apiKey ? "FOUND" : "MISSING");
  if (!apiKey) return;

  try {
    console.log(`Testing stable v1 URL: ${url}`);
    const response = await axios.post(`${url}?key=${apiKey}`, {
      contents: [{ parts: [{ text: "Respond in JSON format with key 'message'. Value: 'Hello standard v1'" }] }],
      generationConfig: {
        temperature: 0.7,
        maxOutputTokens: 100,
        // responseMimeType: 'application/json' // REMOVED
      }
    });
    console.log(`✅ SUCCESS [${response.status}]`);
    console.log("Response:", JSON.stringify(response.data.candidates[0].content.parts[0].text));
  } catch (error) {
    console.log(`❌ FAILED: ${error.message}`);
    if (error.response?.data) {
      console.log("Details:", JSON.stringify(error.response.data.error.message));
    }
  }
}

test();
