const fs = require('fs');
const path = 'd:\\E\\MobileApplication\\Project\\backend-js\\src\\services\\AIService.js';
let content = fs.readFileSync(path, 'utf8');

const targetStr = '- REGIONAL FOCUS:';

if (content.indexOf(targetStr) > -1) {
  const startIdx = content.indexOf(targetStr);
  const endIdx = content.indexOf('\n', startIdx);
  
  const oldLine = content.substring(startIdx, endIdx);
  
  // Replace the exact found line
  const newLine = '          - REGIONAL FOCUS (CRITICAL): The user is in ${locationStr}. You MUST prioritize diverse, strictly authentic traditional food items from this EXACT State/Country. If the user is in Tamil Nadu or South India, emphasize healthy idlis, ragi dosas with iron-rich chutneys, koozh, or poriyal. If in North India, give light local rotis/dals. DO NOT offer generic choices.';
  
  content = content.replace(oldLine, newLine);
  fs.writeFileSync(path, content, 'utf8');
  console.log('Prompt updated successfully using indexOf!');
} else {
  console.log('Target string "- REGIONAL FOCUS:" not found in content!');
}
