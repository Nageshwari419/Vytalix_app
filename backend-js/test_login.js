const fetch = require('node-fetch'); // Depending on node version, might need plain http
// Let's use vanilla http to be safe
const http = require('http');

const data = JSON.stringify({
  email: 'nageshwari419@gmail.com',
  password: 'somepassword'
});

const options = {
  hostname: 'localhost',
  port: 4000,
  path: '/api/auth/login',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Content-Length': data.length
  }
};

const req = http.request(options, res => {
  console.log(`STATUS: ${res.statusCode}`);
  let body = '';
  res.on('data', d => body += d);
  res.on('end', () => console.log('BODY:', body));
});

req.on('error', e => console.error(e));
req.write(data);
req.end();
