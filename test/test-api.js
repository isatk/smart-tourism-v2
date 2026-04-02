const http = require('http');
async function get(path) {
  return new Promise((resolve, reject) => {
    const options = { hostname: 'localhost', port: 3000, path, method: 'GET', headers: {} };
    const req = http.request(options, (res) => {
      let body = '';
      res.on('data', c => body += c);
      res.on('end', () => resolve({ status: res.statusCode, body }));
    });
    req.on('error', reject);
    req.end();
  });
}
async function post(path, data) {
  const body = JSON.stringify(data);
  return new Promise((resolve, reject) => {
    const options = { hostname: 'localhost', port: 3000, path, method: 'POST', headers: { 'Content-Type': 'application/json', 'Content-Length': Buffer.byteLength(body) } };
    const req = http.request(options, (res) => {
      let body = '';
      res.on('data', c => body += c);
      res.on('end', () => resolve({ status: res.statusCode, body }));
    });
    req.on('error', reject);
    req.write(body);
    req.end();
  });
}
async function main() {
  const endpoints = [
    '/api/health',
    '/api/attractions',
    '/api/guide/routes',
    '/api/hotels',
    '/api/attraction-tickets',
    '/api/orders',
    '/api/users',
    '/api/auth/profile',
  ];
  for (const ep of endpoints) {
    const r = await get(ep);
    const body = r.body.substring(0, 100);
    console.log(`${ep}: ${r.status} ${body}`);
  }
  // Try login
  const login = await post('/api/auth/login', { username: 'admin', password: 'admin123' });
  console.log('Login:', login.status, login.body.substring(0, 200));
}
main().catch(console.error);
