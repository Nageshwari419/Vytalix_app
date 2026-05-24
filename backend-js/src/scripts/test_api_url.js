const axios = require('axios');
const path = require('path');
require('dotenv').config({ path: 'd:\\E\\MobileApplication\\Project\\backend-js\\.env' });

const apiKey = process.env.GEMINI_API_KEY;

const urls = [
  'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent',
  'https://generativelanguage.googleapis.com/v1/models/gemini-1.5-flash:generateContent',
  'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent',
  'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-pro:generateContent',
];

async function test() {
  console.log("Using API Key:", apiKey ? "FOUND" : "MISSING");
  if (!apiKey) return;

  for (const url of urls) {
    try {
      console.log(`\nTesting: ${url}`);
      const response = await axios.post(`${url}?key=${apiKey}`, {
        contents: [{ parts: [{ text: "Hello, respond 'OK' and output a valid JSON with key: message." }] }],
        generationConfig: {
          temperature: 0.7,
          maxOutputTokens: 100,
          responseMimeType: 'application/json'
        }
      });
      console.log(`✅ SUCCESS [${response.status}]`);
      console.log(JSON.stringify(response.data.candidates[0].content.parts[0].text));
      break; // Stop if we find one
    } catch (error) {
      console.log(`❌ FAILED: ${error.message}`);
      if (error.response?.data) {
        console.log("Details:", JSON.stringify(error.response.data.error.message));
      }
    }
  }
}

test();
