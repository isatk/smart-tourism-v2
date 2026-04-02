const http = require('http');
const body = JSON.stringify({ username: 'admin', password: 'admin123' });
console.log('Sending body:', body);
const req = http.request({
  hostname: 'localhost', port: 3000, path: '/api/auth/login',
  method: 'POST',
  headers: { 'Content-Type': 'application/json', 'Content-Length': Buffer.byteLength(body) }
}, (res) => {
  let data = '';
  res.on('data', c => data += c);
  res.on('end', () => {
    console.log('Status:', res.statusCode);
    console.log('Body:', data.substring(0, 300));
    console.log('Body bytes:', Buffer.from(data).toString('hex').substring(0, 100));
  });
});
req.on('error', e => console.log('Error:', e.message));
req.write(body);
req.end();
