const fs = require('fs');
const path = './src/services/AIService.js';

let content = fs.readFileSync(path, 'utf8');

// Match everything between '- REGIONAL FOCUS:' and 'clichés.' ignoring line breaks/spaces
const match = content.match(/- REGIONAL FOCUS:[\s\S]*?standard clichés\./);

if (match) {
  console.log('Found full match for replacement!');
  const newLine = '- REGIONAL FOCUS (CRITICAL): The user is in ${locationStr}. You MUST prioritize diverse, strictly authentic traditional food items from this EXACT State/Country. If the user is in Tamil Nadu or South India, emphasize healthy idlis, ragi dosas with iron-rich chutneys, koozh, or poriyal. If in North India, give light local rotis/dals. DO NOT offer generic choices.';
  
  content = content.replace(match[0], newLine);
  fs.writeFileSync(path, content, 'utf8');
  console.log('Prompt updated successfully using loose match!');
} else {
  console.log('Loose match failed inside script!');
}
