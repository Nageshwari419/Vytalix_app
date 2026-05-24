const fs = require('fs');
const path = 'd:\\E\\MobileApplication\\Project\\backend-js\\src\\services\\AIService.js';
let content = fs.readFileSync(path, 'utf8');

const target = '          - REGIONAL FOCUS: The user is in ${locationStr}. You MUST prioritize diverse traditional dishes from this specific region. Do NOT just mention standard clichés.';
const replacement = '          - REGIONAL FOCUS (CRITICAL): The user is in ${locationStr}. You MUST prioritize diverse, strictly authentic traditional dishes from this EXACT State/Country. If the user is in Tamil Nadu or South India, emphasize healthy idlis, ragi dosas with iron-rich chutneys, koozh, or poriyal. If in North India, use light rotis/dals. DO NOT suggest items outside or beyond their primary local diet boundary.';

if (content.includes(target)) {
  content = content.replace(target, replacement);
  fs.writeFileSync(path, content, 'utf8');
  console.log('Prompt updated successfully!');
} else {
  console.log('Target content not found in AIService.js');
  // Let's try matching without the leading spaces
  const trimmedTarget = '- REGIONAL FOCUS: The user is in ${locationStr}. You MUST prioritize diverse traditional dishes from this specific region.';
  if (content.includes(trimmedTarget)) {
     content = content.replace(trimmedTarget, '- REGIONAL FOCUS (CRITICAL): The user is in ${locationStr}. You MUST prioritize diverse, authentic traditional dishes from this EXACT State/Country.');
     fs.writeFileSync(path, content, 'utf8');
     console.log('Prompt updated with trimmed fallback!');
  }
}
