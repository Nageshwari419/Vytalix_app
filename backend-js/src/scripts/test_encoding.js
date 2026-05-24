const fs = require('fs');
const path = './src/services/AIService.js';

const buffer = fs.readFileSync(path);
console.log('Total Buffer Length:', buffer.length);

// Print first 50 bytes as hex
console.log('First 50 Bytes:', buffer.slice(0, 50).toString('hex'));

// Convert to string and search "REGIONAL"
const content = buffer.toString('utf8');
console.log('Includes REGIONAL:', content.includes('REGIONAL'));

// Look for characters separated by nulls (UTF-16)
if (content.includes('R\0E\0G\0I\0O\0N\0A\0L')) {
  console.log('File is saved in UTF-16 encoding!');
} else {
  console.log('File does NOT seem to be UTF-16!');
}
