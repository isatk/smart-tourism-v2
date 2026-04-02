/**
 * Jest测试环境初始化
 * 设置测试环境变量、Mock数据库连接等
 */

// 设置测试环境
process.env.NODE_ENV = 'test';
process.env.DB_HOST = '192.168.1.5';
process.env.DB_PORT = '3306';
process.env.DB_USER = 'root';
process.env.DB_PASSWORD = 'root';
process.env.DB_NAME = 'weiqing_test';
process.env.JWT_SECRET = 'test-jwt-secret-key-for-unit-testing';

// 全局测试超时
jest.setTimeout(15000);

// 全局afterAll确保清理
afterAll(async () => {
  // 等待所有连接关闭
  await new Promise(resolve => setTimeout(resolve, 500));
});

console.log('✅ 测试环境初始化完成');
console.log(`   DB: ${process.env.DB_HOST}/${process.env.DB_NAME}`);
console.log(`   NODE_ENV: ${process.env.NODE_ENV}`);
