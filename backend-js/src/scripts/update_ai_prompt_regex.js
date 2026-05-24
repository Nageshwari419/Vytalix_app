const fs = require('fs');
const path = 'd:\\E\\MobileApplication\Project\\backend-js\\src\\services\\AIService.js';
let content = fs.readFileSync(path, 'utf8');

// Using regex to ignore leading spaces
const targetRegex = /- REGIONAL FOCUS: The user is in \$\{locationStr\}\. You MUST prioritize diverse traditional dishes from this specific region\. Do NOT just mention standard clichés\./;

const replacement = '- REGIONAL FOCUS (CRITICAL): The user is in ${locationStr}. You MUST prioritize diverse, strictly authentic traditional dishes from this EXACT State/Country. If the user is in Tamil Nadu or South India, emphasize healthy idlis, ragi dosas with iron-rich chutneys, koozh, or poriyal. If in North India, use light rotis/dals. DO NOT suggest items outside or beyond their primary local diet boundary.';

if (targetRegex.test(content)) {
  content = content.replace(targetRegex, replacement);
  fs.writeFileSync(path, content, 'utf8');
  console.log('Prompt updated successfully using Regex!');
} else {
  console.log('Target Regex not found in AIService.js');
}
