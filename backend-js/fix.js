const fs = require('fs');
const path = require('path');

const filePath = path.join(__dirname, 'src', 'services', 'AIService.js');
if (!fs.existsSync(filePath)) {
  console.error("File not found:", filePath);
  process.exit(1);
}

let content = fs.readFileSync(filePath, 'utf8');

// Replace \${ with ${
content = content.replace(/\\\${/g, '${');

// Replace \` with `
content = content.replace(/\\`/g, '`');

fs.writeFileSync(filePath, content, 'utf8');
console.log('Fixed AIService.js');
