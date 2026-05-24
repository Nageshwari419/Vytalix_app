const fs = require('fs');
const path = './src/services/AIService.js';
let content = fs.readFileSync(path, 'utf8');
let lines = content.split('\n');

let found = false;
for (let i = 0; i < lines.length; i++) {
  if (lines[i].includes('REGIONAL FOCUS:')) {
    lines[i] = '          - REGIONAL FOCUS (CRITICAL): The user is in ${locationStr}. You MUST prioritize diverse, strictly authentic traditional food items from this EXACT State/Country. If the user is in Tamil Nadu or South India, emphasize healthy idlis, ragi dosas with iron-rich chutneys, koozh, or poriyal. If in North India, give light local rotis/dals. DO NOT offer generic choices.';
    found = true;
    break;
  }
}

if (found) {
  fs.writeFileSync(path, lines.join('\n'), 'utf8');
  console.log('Prompt updated successfully using line split!');
} else {
  console.log('REGIONAL FOCUS not found in file!');
}
