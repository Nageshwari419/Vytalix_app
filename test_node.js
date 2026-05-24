const fs = require('fs');

const outputPath = 'd:\\E\\MobileApplication\\Project\\verify_output_test.txt';

try {
  fs.writeFileSync(outputPath, 'Hello from Node!');
  console.log('Success file written');
} catch (e) {
  console.error('Error:', e.message);
  fs.writeFileSync('d:\\E\\MobileApplication\\Project\\verify_output_error.txt', e.message);
}
