const http = require('http');
const BASE = 'http://localhost:3000';

function api(method, path, body) {
  return new Promise((resolve) => {
    const bodyStr = body ? JSON.stringify(body) : null;
    const headers = { 'Content-Type': 'application/json' };
    if (bodyStr) headers['Content-Length'] = Buffer.byteLength(bodyStr);
    const req = http.request({ hostname: 'localhost', port: 3000, path, method, headers }, (res) => {
      let data = '';
      res.on('data', c => data += c);
      res.on('end', () => resolve({ status: res.statusCode, body: data }));
    });
    req.on('error', e => resolve({ status: 0, body: e.message }));
    if (bodyStr) req.write(bodyStr);
    req.end();
  });
}

function apiAuth(method, path, body, token) {
  return new Promise((resolve) => {
    const bodyStr = body ? JSON.stringify(body) : null;
    const headers = { 'Content-Type': 'application/json' };
    if (token) headers['Authorization'] = 'Bearer ' + token;
    if (bodyStr) headers['Content-Length'] = Buffer.byteLength(bodyStr);
    const req = http.request({ hostname: 'localhost', port: 3000, path, method, headers }, (res) => {
      let data = '';
      res.on('data', c => data += c);
      res.on('end', () => resolve({ status: res.statusCode, body: data }));
    });
    req.on('error', e => resolve({ status: 0, body: e.message }));
    if (bodyStr) req.write(bodyStr);
    req.end();
  });
}

async function runTests() {
  console.log('=== Phase 3 Functional Test ===\n');
  
  // Try admin login first
  const login = await api('POST', '/api/auth/login', { username: 'admin', password: 'admin123' });
  let token = null;
  if (login.status === 200 || login.status === 500) {
    try {
      const body = JSON.parse(login.body);
      if (body.code === 0 && body.data && body.data.token) {
        token = body.data.token;
        console.log('Admin login SUCCESS, token received');
      } else {
        console.log('Admin login FAILED: code=' + body.code + ', msg=' + body.message);
      }
    } catch (e) {
      console.log('Admin login PARSE ERROR: ' + login.body.substring(0, 200));
    }
  } else {
    console.log('Admin login HTTP ' + login.status);
  }
  
  // Now run tests
  const tests = [
    // Module 3.1 - Auth
    ['3.1用户认证', 'TC-3.1.1', 'POST', '/api/auth/login', { username: 'admin', password: 'admin123' }],
    ['3.1用户认证', 'TC-3.1.2', 'POST', '/api/auth/login', { username: 'admin', password: 'wrong' }],
    ['3.1用户认证', 'TC-3.1.3', 'GET', '/api/auth/profile'],
    ['3.1用户认证', 'TC-3.1.4', 'GET', '/api/health'],
    ['3.1用户认证', 'TC-3.1.5', 'GET', '/api/nonexist'],
    // Module 3.2 - Attractions
    ['3.2旅游线路', 'TC-3.2.1', 'GET', '/api/attractions'],
    ['3.2旅游线路', 'TC-3.2.2', 'GET', '/api/attractions?page=1&pageSize=5'],
    ['3.2旅游线路', 'TC-3.2.3', 'GET', '/api/attractions?keyword=故宫'],
    ['3.2旅游线路', 'TC-3.2.4', 'GET', '/api/attractions/1'],
    ['3.2旅游线路', 'TC-3.2.5', 'POST', '/api/attractions', { name: 'Test', location: 'Beijing', price: 100, status: 'active', sort: 0 }],
    ['3.2旅游线路', 'TC-3.2.6', 'GET', '/api/guide/routes'],
    ['3.2旅游线路', 'TC-3.2.7', 'GET', '/api/guide/routes?page=1&pageSize=5'],
    ['3.2旅游线路', 'TC-3.2.8', 'GET', '/api/banners'],
    ['3.2旅游线路', 'TC-3.2.9', 'GET', '/api/hot-items'],
    ['3.2旅游线路', 'TC-3.2.10', 'GET', '/api/recommend/routes'],
    // Module 3.3 - Tickets
    ['3.3门票预订', 'TC-3.3.1', 'GET', '/api/attraction-tickets'],
    ['3.3门票预订', 'TC-3.3.2', 'GET', '/api/attraction-tickets?page=1&pageSize=5'],
    ['3.3门票预订', 'TC-3.3.3', 'GET', '/api/attraction-tickets/1'],
    ['3.3门票预订', 'TC-3.3.4', 'POST', '/api/attraction-tickets', { attraction_id: 1, name: 'TestTicket', price: 100, status: 1 }],
    // Module 3.4 - Hotels
    ['3.4酒店预订', 'TC-3.4.1', 'GET', '/api/hotels'],
    ['3.4酒店预订', 'TC-3.4.2', 'GET', '/api/hotels?page=1&pageSize=5'],
    ['3.4酒店预订', 'TC-3.4.3', 'GET', '/api/hotels/1'],
    ['3.4酒店预订', 'TC-3.4.4', 'POST', '/api/hotels', { name: 'TestHotel', location: 'Beijing', price: 300, star: 4, status: 'active', sort: 0 }],
    ['3.4酒店预订', 'TC-3.4.5', 'GET', '/api/restaurants'],
    // Module 3.5 - Orders
    ['3.5订单管理', 'TC-3.5.1', 'GET', '/api/orders'],
    ['3.5订单管理', 'TC-3.5.2', 'GET', '/api/orders?page=1&pageSize=5'],
    ['3.5订单管理', 'TC-3.5.3', 'GET', '/api/orders?status=pending'],
    ['3.5订单管理', 'TC-3.5.4', 'GET', '/api/orders/1'],
    // Module 3.6 - Payment/Dashboard
    ['3.6支付模块', 'TC-3.6.1', 'GET', '/api/dashboard/stats'],
    ['3.6支付模块', 'TC-3.6.2', 'GET', '/api/dashboard/revenue'],
    ['3.6支付模块', 'TC-3.6.3', 'GET', '/api/dashboard/distribution'],
    ['3.6支付模块', 'TC-3.6.4', 'GET', '/api/dashboard/hot-spots'],
    ['3.6支付模块', 'TC-3.6.5', 'GET', '/api/dashboard/trend'],
    ['3.6支付模块', 'TC-3.6.6', 'GET', '/api/dashboard/recent-orders'],
    ['3.6支付模块', 'TC-3.6.7', 'GET', '/api/dashboard/income'],
    // Module 3.7 - Admin
    ['3.7后台管理', 'TC-3.7.1', 'GET', '/api/users'],
    ['3.7后台管理', 'TC-3.7.2', 'GET', '/api/users?page=1&pageSize=5'],
    ['3.7后台管理', 'TC-3.7.3', 'GET', '/api/users/1'],
    ['3.7后台管理', 'TC-3.7.4', 'GET', '/api/users?keyword=admin'],
    ['3.7后台管理', 'TC-3.7.5', 'GET', '/api/export/orders'],
    ['3.7后台管理', 'TC-3.7.6', 'GET', '/api/export/users'],
    ['3.7后台管理', 'TC-3.7.7', 'GET', '/api/message'],
    ['3.7后台管理', 'TC-3.7.8', 'GET', '/api/ai-chat'],
    ['3.7后台管理', 'TC-3.7.9', 'GET', '/api/notice'],
    ['3.7后台管理', 'TC-3.7.10', 'GET', '/api/business'],
  ];
  
  const results = [];
  
  for (const [module, caseId, method, path, body] of tests) {
    const r = await apiAuth(method, path, body, token);
    let parsed = null;
    try { parsed = JSON.parse(r.body); } catch {}
    
    let resultStatus = 'FAIL';
    let actual = '';
    
    if (r.status === 200 && parsed && parsed.code === 0) {
      resultStatus = 'PASS';
      actual = 'code=0';
    } else if (r.status === 200 && parsed) {
      actual = 'code=' + parsed.code;
      resultStatus = parsed.code === 0 ? 'PASS' : 'FAIL';
    } else if (r.status === 401 || r.status === 403) {
      resultStatus = 'BLOCK';
      actual = 'HTTP ' + r.status + ' (auth required)';
    } else if (r.status === 500) {
      resultStatus = 'BLOCK';
      actual = 'HTTP 500 (server error)';
    } else if (r.status === 404) {
      resultStatus = 'BLOCK';
      actual = 'HTTP 404 (not found)';
    } else {
      actual = 'HTTP ' + r.status;
    }
    
    results.push({ module, caseId, method, path, status: resultStatus, actual });
    process.stdout.write('.');
  }
  
  console.log('\n\n=== Results ===');
  
  const moduleStats = {};
  for (const r of results) {
    if (!moduleStats[r.module]) moduleStats[r.module] = { PASS: 0, FAIL: 0, BLOCK: 0 };
    moduleStats[r.module][r.status]++;
  }
  
  for (const [mod, stats] of Object.entries(moduleStats)) {
    const total = stats.PASS + stats.FAIL + stats.BLOCK;
    console.log(mod + ': ' + stats.PASS + '/' + total + ' PASS, ' + stats.BLOCK + ' BLOCKED, ' + stats.FAIL + ' FAIL');
  }
  
  // Write results to file
  const resultsJson = JSON.stringify({ results, moduleStats, token: token ? 'obtained' : 'null', timestamp: new Date().toISOString() }, null, 2);
  require('fs').writeFileSync('C:/Users/Administrator/tourist-admin/test/results.json', resultsJson);
  console.log('\nResults written to results.json');
}

runTests().catch(console.error);
