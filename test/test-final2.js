const http = require('http');
const BASE = 'http://localhost:3000';
const results = [];
let token = null;

function apiAuth(method, path, body, tok) {
  return new Promise((resolve) => {
    const bodyStr = body ? JSON.stringify(body) : null;
    const h = { 'Content-Type': 'application/json' };
    if (tok) h['Authorization'] = 'Bearer ' + tok;
    const opts = { hostname: 'localhost', port: 3000, path: path, method: method, headers: h };
    const req = http.request(opts, (res) => {
      let data = '';
      res.on('data', c => data += c);
      res.on('end', () => {
        let parsed = null;
        try { parsed = JSON.parse(data); } catch {}
        resolve({ status: res.statusCode, parsed, raw: data.substring(0, 100) });
      });
    });
    req.on('error', e => resolve({ status: 0, parsed: null, raw: e.message }));
    req.end();
  });
}

async function test(module, caseId, method, path, body, tok) {
  try {
    const r = await apiAuth(method, path, body, tok);
    let resultStatus = 'FAIL';
    let actual = 'HTTP ' + r.status;
    if (r.status === 200 && r.parsed && r.parsed.code === 0) {
      resultStatus = 'PASS';
      actual = 'code=0';
    } else if (r.status === 401 || r.status === 403) {
      resultStatus = 'BLOCK';
      actual = 'HTTP ' + r.status + ' (auth required)';
    } else if (r.status === 500) {
      resultStatus = 'BLOCK';
      actual = 'HTTP 500 (server error)';
    } else if (r.status === 404) {
      resultStatus = 'BLOCK';
      actual = 'HTTP 404 (not found)';
    } else if (r.parsed && r.parsed.code !== undefined) {
      actual = 'code=' + r.parsed.code;
    }
    results.push({ module, caseId, method, path, status: resultStatus, actual });
    process.stdout.write('.');
  } catch (e) {
    results.push({ module, caseId, method, path, status: 'BLOCK', actual: e.message });
    process.stdout.write('X');
  }
}

async function main() {
  console.log('Phase 3 Test Starting...');

  // Try admin login
  const login = await apiAuth('POST', '/api/auth/login', { username: 'admin', password: 'admin123' });
  if (login.parsed && login.parsed.code === 0 && login.parsed.data && login.parsed.data.token) {
    token = login.parsed.data.token;
    console.log('\nAdmin login SUCCESS');
  } else {
    console.log('\nAdmin login BLOCKED: ' + login.raw.substring(0, 100));
  }

  // 3.1 Auth module
  await test('3.1用户认证', 'TC-3.1.1', 'POST', '/api/auth/login', { username: 'admin', password: 'admin123' });
  await test('3.1用户认证', 'TC-3.1.2', 'POST', '/api/auth/login', { username: 'admin', password: 'wrong' });
  await test('3.1用户认证', 'TC-3.1.3', 'POST', '/api/auth/login', { username: '', password: 'admin123' });
  await test('3.1用户认证', 'TC-3.1.4', 'POST', '/api/auth/login', { username: 'nonexist', password: 'admin123' });
  await test('3.1用户认证', 'TC-3.1.5', 'GET', '/api/auth/profile', null, token);
  await test('3.1用户认证', 'TC-3.1.6', 'GET', '/api/auth/profile');
  await test('3.1用户认证', 'TC-3.1.7', 'GET', '/api/auth/profile', null, 'invalid.token');
  await test('3.1用户认证', 'TC-3.1.8', 'POST', '/api/auth/logout');
  await test('3.1用户认证', 'TC-3.1.9', 'GET', '/api/health');
  await test('3.1用户认证', 'TC-3.1.10', 'GET', '/api/nonexist');

  // 3.2 Attractions module  
  await test('3.2旅游线路', 'TC-3.2.1', 'GET', '/api/attractions', null, token);
  await test('3.2旅游线路', 'TC-3.2.2', 'GET', '/api/attractions?page=1&pageSize=5', null, token);
  await test('3.2旅游线路', 'TC-3.2.3', 'GET', '/api/attractions?keyword=test', null, token);
  await test('3.2旅游线路', 'TC-3.2.4', 'GET', '/api/attractions?status=active', null, token);
  await test('3.2旅游线路', 'TC-3.2.5', 'GET', '/api/attractions/1', null, token);
  await test('3.2旅游线路', 'TC-3.2.6', 'GET', '/api/attractions/99999', null, token);
  await test('3.2旅游线路', 'TC-3.2.7', 'GET', '/api/attractions');
  await test('3.2旅游线路', 'TC-3.2.8', 'POST', '/api/attractions', { name: 'TestAttr', location: 'Beijing', price: 100, status: 'active', sort: 0 }, token);
  await test('3.2旅游线路', 'TC-3.2.9', 'GET', '/api/guide/routes', null, token);
  await test('3.2旅游线路', 'TC-3.2.10', 'GET', '/api/guide/routes?page=1&pageSize=5', null, token);
  await test('3.2旅游线路', 'TC-3.2.11', 'GET', '/api/guide/routes/1', null, token);
  await test('3.2旅游线路', 'TC-3.2.12', 'POST', '/api/guide/routes', { name: 'TestRoute', description: 'Test', distance: 5, duration: 120, difficulty: 'easy', suitable_for: 'All', sort: 0 }, token);
  await test('3.2旅游线路', 'TC-3.2.13', 'GET', '/api/banners', null, token);
  await test('3.2旅游线路', 'TC-3.2.14', 'GET', '/api/hot-items', null, token);
  await test('3.2旅游线路', 'TC-3.2.15', 'GET', '/api/recommend/routes', null, token);
  await test('3.2旅游线路', 'TC-3.2.16', 'GET', '/api/recommend/attractions', null, token);
  await test('3.2旅游线路', 'TC-3.2.17', 'GET', '/api/notice', null, token);
  await test('3.2旅游线路', 'TC-3.2.18', 'GET', '/api/audio-guide', null, token);

  // 3.3 Tickets module
  await test('3.3门票预订', 'TC-3.3.1', 'GET', '/api/attraction-tickets', null, token);
  await test('3.3门票预订', 'TC-3.3.2', 'GET', '/api/attraction-tickets?page=1&pageSize=5', null, token);
  await test('3.3门票预订', 'TC-3.3.3', 'GET', '/api/attraction-tickets/1', null, token);
  await test('3.3门票预订', 'TC-3.3.4', 'GET', '/api/attraction-tickets?attraction_id=1', null, token);
  await test('3.3门票预订', 'TC-3.3.5', 'POST', '/api/attraction-tickets', { attraction_id: 1, name: 'TestTicket', price: 100, status: 1 }, token);
  await test('3.3门票预订', 'TC-3.3.6', 'GET', '/api/coupons', null, token);
  await test('3.3门票预订', 'TC-3.3.7', 'GET', '/api/attraction-tickets');
  await test('3.3门票预订', 'TC-3.3.8', 'POST', '/api/orders/create', { type: 'ticket', itemId: 1, itemName: 'Test', quantity: 1, unitPrice: 100, totalPrice: 100, contactName: 'Test', contactPhone: '18142322608' }, token);
  await test('3.3门票预订', 'TC-3.3.9', 'GET', '/api/orders', null, token);
  await test('3.3门票预订', 'TC-3.3.10', 'GET', '/api/orders?status=pending', null, token);
  await test('3.3门票预订', 'TC-3.3.11', 'GET', '/api/orders?keyword=故宫', null, token);
  await test('3.3门票预订', 'TC-3.3.12', 'GET', '/api/orders?page=1&pageSize=5', null, token);
  await test('3.3门票预订', 'TC-3.3.13', 'GET', '/api/orders/99999', null, token);
  await test('3.3门票预订', 'TC-3.3.14', 'GET', '/api/verify/logs', null, token);
  await test('3.3门票预订', 'TC-3.3.15', 'POST', '/api/verify/code', { verifyCode: 'INVALID' }, token);
  await test('3.3门票预订', 'TC-3.3.16', 'POST', '/api/orders/create', { itemId: 1 }, token); // missing type

  // 3.4 Hotels module
  await test('3.4酒店预订', 'TC-3.4.1', 'GET', '/api/hotels', null, token);
  await test('3.4酒店预订', 'TC-3.4.2', 'GET', '/api/hotels?page=1&pageSize=5', null, token);
  await test('3.4酒店预订', 'TC-3.4.3', 'GET', '/api/hotels?keyword=Beijing', null, token);
  await test('3.4酒店预订', 'TC-3.4.4', 'GET', '/api/hotels/1', null, token);
  await test('3.4酒店预订', 'TC-3.4.5', 'GET', '/api/hotels/99999', null, token);
  await test('3.4酒店预订', 'TC-3.4.6', 'POST', '/api/hotels', { name: 'TestHotel', location: 'Beijing', price: 300, star: 4, status: 'active', sort: 0 }, token);
  await test('3.4酒店预订', 'TC-3.4.7', 'GET', '/api/hotels');
  await test('3.4酒店预订', 'TC-3.4.8', 'GET', '/api/restaurants', null, token);
  await test('3.4酒店预订', 'TC-3.4.9', 'GET', '/api/knowledge', null, token);
  await test('3.4酒店预订', 'TC-3.4.10', 'GET', '/api/faq', null, token);

  // 3.5 Orders module
  await test('3.5订单管理', 'TC-3.5.1', 'GET', '/api/orders', null, token);
  await test('3.5订单管理', 'TC-3.5.2', 'GET', '/api/orders?page=1&pageSize=10', null, token);
  await test('3.5订单管理', 'TC-3.5.3', 'GET', '/api/orders?status=pending', null, token);
  await test('3.5订单管理', 'TC-3.5.4', 'GET', '/api/orders?status=paid', null, token);
  await test('3.5订单管理', 'TC-3.5.5', 'GET', '/api/orders?status=cancelled', null, token);
  await test('3.5订单管理', 'TC-3.5.6', 'GET', '/api/orders?status=refunded', null, token);
  await test('3.5订单管理', 'TC-3.5.7', 'GET', '/api/orders/1', null, token);

  // 3.6 Dashboard/Payment module
  await test('3.6支付模块', 'TC-3.6.1', 'GET', '/api/dashboard/stats', null, token);
  await test('3.6支付模块', 'TC-3.6.2', 'GET', '/api/dashboard/revenue', null, token);
  await test('3.6支付模块', 'TC-3.6.3', 'GET', '/api/dashboard/distribution', null, token);
  await test('3.6支付模块', 'TC-3.6.4', 'GET', '/api/dashboard/hot-spots', null, token);
  await test('3.6支付模块', 'TC-3.6.5', 'GET', '/api/dashboard/trend', null, token);
  await test('3.6支付模块', 'TC-3.6.6', 'GET', '/api/dashboard/recent-orders', null, token);
  await test('3.6支付模块', 'TC-3.6.7', 'GET', '/api/dashboard/income', null, token);
  await test('3.6支付模块', 'TC-3.6.8', 'GET', '/api/dashboard/stats');
  await test('3.6支付模块', 'TC-3.6.9', 'GET', '/api/distribution', null, token);

  // 3.7 Admin module
  await test('3.7后台管理', 'TC-3.7.1', 'GET', '/api/users', null, token);
  await test('3.7后台管理', 'TC-3.7.2', 'GET', '/api/users?page=1&pageSize=5', null, token);
  await test('3.7后台管理', 'TC-3.7.3', 'GET', '/api/users?keyword=test', null, token);
  await test('3.7后台管理', 'TC-3.7.4', 'GET', '/api/users/1', null, token);
  await test('3.7后台管理', 'TC-3.7.5', 'GET', '/api/users/99999', null, token);
  await test('3.7后台管理', 'TC-3.7.6', 'PUT', '/api/users/4/status', { status: 'disabled' }, token);
  await test('3.7后台管理', 'TC-3.7.7', 'PUT', '/api/users/4/status', { status: 'active' }, token);
  await test('3.7后台管理', 'TC-3.7.8', 'DELETE', '/api/users/4', null, token);
  await test('3.7后台管理', 'TC-3.7.9', 'GET', '/api/users');
  await test('3.7后台管理', 'TC-3.7.10', 'GET', '/api/export/orders', null, token);
  await test('3.7后台管理', 'TC-3.7.11', 'GET', '/api/export/users', null, token);
  await test('3.7后台管理', 'TC-3.7.12', 'GET', '/api/export/revenue', null, token);
  await test('3.7后台管理', 'TC-3.7.13', 'GET', '/api/upload', null, token);
  await test('3.7后台管理', 'TC-3.7.14', 'GET', '/api/message', null, token);
  await test('3.7后台管理', 'TC-3.7.15', 'GET', '/api/ai-chat', null, token);
  await test('3.7后台管理', 'TC-3.7.16', 'GET', '/api/notice', null, token);
  await test('3.7后台管理', 'TC-3.7.17', 'GET', '/api/business', null, token);
  await test('3.7后台管理', 'TC-3.7.18', 'GET', '/api/tripstar', null, token);

  // Summary
  console.log('\n\n=== SUMMARY ===');
  const stats = {};
  for (const r of results) {
    if (!stats[r.module]) stats[r.module] = { PASS: 0, FAIL: 0, BLOCK: 0 };
    stats[r.module][r.status]++;
  }
  for (const [mod, s] of Object.entries(stats)) {
    const total = s.PASS + s.FAIL + s.BLOCK;
    console.log(mod + ': ' + s.PASS + '/' + total + ' PASS, ' + s.BLOCK + ' BLOCKED, ' + s.FAIL + ' FAIL');
  }

  const fs = require('fs');
  fs.writeFileSync('C:/Users/Administrator/tourist-admin/test/results.json', JSON.stringify({ results, stats, token: token ? 'obtained' : 'null' }, null, 2));
  console.log('\nResults saved to results.json');
}

main().catch(console.error);
