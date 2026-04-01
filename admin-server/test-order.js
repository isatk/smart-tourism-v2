const http = require('http');

function post(path, data, token) {
  return new Promise((resolve, reject) => {
    const body = JSON.stringify(data);
    const opts = {
      hostname: 'localhost', port: 3001, path, method: 'POST',
      headers: { 'Content-Type': 'application/json', 'Content-Length': Buffer.byteLength(body), ...(token ? { 'Authorization': `Bearer ${token}` } : {}) }
    };
    const req = http.request(opts, res => {
      let d = '';
      res.on('data', c => d += c);
      res.on('end', () => resolve(JSON.parse(d)));
    });
    req.on('error', reject);
    req.write(body);
    req.end();
  });
}

async function test() {
  // 1. 注册测试用户
  console.log('=== 1. 注册用户 ===');
  const phone = '13800138001';
  let res = await post('/api/user/register', { phone, password: 'test1234', nickname: 'TestUser' });
  console.log(res);
  const token = res.data?.token;
  if (!token) { console.log('No token, trying login...'); res = await post('/api/user/login', { phone, password: 'test1234' }); console.log(res); }
  const tk = res.data?.token;
  console.log('Token:', tk ? tk.substring(0, 20) + '...' : 'NONE');

  // 2. 创建订单
  console.log('\n=== 2. 创建订单 ===');
  res = await post('/api/orders/create', {
    type: 'ticket',
    itemId: 1,
    itemName: '故宫博物院',
    itemImage: '',
    quantity: 1,
    unitPrice: 66,
    visitDate: '2026-03-28',
    contactName: 'Test',
    contactPhone: '13800138001'
  }, tk);
  console.log(res);
  
  const orderId = res.data?.id;
  const verifyCode = res.data?.verifyCode;
  
  if (orderId) {
    // 3. 模拟支付
    console.log('\n=== 3. 模拟支付 ===');
    res = await post(`/api/orders/${orderId}/pay`, {}, tk);
    console.log(res);
    
    // 4. 核销码验证
    if (verifyCode) {
      console.log('\n=== 4. 核销码验证 ===');
      res = await post('/api/verify/code', { verifyCode });
      console.log(res);
    }
  }
  
  console.log('\n=== 完成 ===');
}

test().catch(e => console.error(e.message));
