const http = require('http');

const body = JSON.stringify({verifyCode: 'SYE37B'});
const req = http.request({
  hostname: 'localhost',
  port: 3000,
  path: '/api/verify/code',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(body)
  }
}, (res) => {
  let data = '';
  res.on('data', c => data += c);
  res.on('end', () => {
    console.log('Status:', res.statusCode);
    console.log('Response:', data);
  });
});
req.on('error', e => console.error('Error:', e));
req.write(body);
req.end();
