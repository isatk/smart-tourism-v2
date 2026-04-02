const http = require('http');
// Try with correct admin credentials (username field)
const body = JSON.stringify({ username: 'admin', password: 'admin123' });
console.log('Body:', body);
const req = http.request({
  hostname: 'localhost', port: 3000, path: '/api/auth/login',
  method: 'POST',
  headers: { 'Content-Type': 'application/json', 'Content-Length': Buffer.byteLength(body) }
}, (res) => {
  let data = '';
  res.on('data', c => data += c);
  res.on('end', () => {
    console.log('Status:', res.statusCode);
    try { console.log('Parsed:', JSON.parse(data)); } catch { console.log('Raw:', data); }
  });
});
req.on('error', e => console.log('Error:', e.message));
req.write(body);
req.end();
