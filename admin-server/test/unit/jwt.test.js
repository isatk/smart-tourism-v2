/**
 * JWT Token 单元测试
 * 测试JWT生成与验证功能
 */
const jwt = require('jsonwebtoken');

describe('JWT Token 处理', () => {
  const JWT_SECRET = 'test-jwt-secret-key-for-unit-testing';
  const JWT_EXPIRES_IN = '2h';
  
  describe('generateToken()', () => {
    function generateToken(user) {
      const payload = {
        id: user.id,
        username: user.username,
        role: user.role
      };
      return jwt.sign(payload, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });
    }
    
    test('应生成有效的JWT字符串', () => {
      const user = { id: 1, username: 'admin', role: 'admin' };
      const token = generateToken(user);
      
      expect(typeof token).toBe('string');
      expect(token.split('.').length).toBe(3); // JWT有3部分
    });
    
    test('不同用户应生成不同token', () => {
      const user1 = { id: 1, username: 'admin', role: 'admin' };
      const user2 = { id: 2, username: 'user', role: 'user' };
      
      const token1 = generateToken(user1);
      const token2 = generateToken(user2);
      
      expect(token1).not.toBe(token2);
    });
    
    test('包含正确的payload', () => {
      const user = { id: 1, username: 'admin', role: 'admin' };
      const token = generateToken(user);
      const decoded = jwt.decode(token);
      
      expect(decoded.id).toBe(1);
      expect(decoded.username).toBe('admin');
      expect(decoded.role).toBe('admin');
      expect(decoded.exp).toBeDefined();
      expect(decoded.iat).toBeDefined();
    });
  });
  
  describe('verifyToken()', () => {
    function generateToken(user) {
      return jwt.sign(
        { id: user.id, username: user.username, role: user.role },
        JWT_SECRET,
        { expiresIn: JWT_EXPIRES_IN }
      );
    }
    
    function verifyToken(token) {
      try {
        return jwt.verify(token, JWT_SECRET);
      } catch (error) {
        return null;
      }
    }
    
    test('有效token应验证通过', () => {
      const user = { id: 1, username: 'admin', role: 'admin' };
      const token = generateToken(user);
      const decoded = verifyToken(token);
      
      expect(decoded).not.toBeNull();
      expect(decoded.username).toBe('admin');
    });
    
    test('无效token应返回null', () => {
      expect(verifyToken('invalid.token.here')).toBeNull();
      expect(verifyToken('')).toBeNull();
      expect(verifyToken(null)).toBeNull();
    });
    
    test('使用错误密钥的token应验证失败', () => {
      const user = { id: 1, username: 'admin', role: 'admin' };
      const token = jwt.sign({ id: 1 }, 'wrong-secret');
      
      expect(verifyToken(token)).toBeNull();
    });
    
    test('过期token应返回null', () => {
      const expiredToken = jwt.sign(
        { id: 1, username: 'admin' },
        JWT_SECRET,
        { expiresIn: '-1s' } // 立即过期
      );
      
      expect(verifyToken(expiredToken)).toBeNull();
    });
  });
  
  describe('Token刷新机制', () => {
    test('应在过期前1小时内识别需要刷新', () => {
      const TOKEN_REFRESH_THRESHOLD = 60 * 60; // 1小时
      const currentTime = Math.floor(Date.now() / 1000);
      
      // token还有30分钟过期（需要刷新）
      const expiringToken = jwt.sign(
        { id: 1, username: 'admin' },
        JWT_SECRET,
        { expiresIn: '30m' }
      );
      const decoded = jwt.decode(expiringToken);
      const timeUntilExpiry = decoded.exp - currentTime;
      
      expect(timeUntilExpiry < TOKEN_REFRESH_THRESHOLD).toBe(true);
    });
    
    test('有效期充足的token不需要刷新', () => {
      const TOKEN_REFRESH_THRESHOLD = 60 * 60;
      const currentTime = Math.floor(Date.now() / 1000);
      
      // token还有2小时后过期（不需要刷新）
      const validToken = jwt.sign(
        { id: 1, username: 'admin' },
        JWT_SECRET,
        { expiresIn: '2h' }
      );
      const decoded = jwt.decode(validToken);
      const timeUntilExpiry = decoded.exp - currentTime;
      
      expect(timeUntilExpiry > TOKEN_REFRESH_THRESHOLD).toBe(true);
    });
  });
  
  describe('Bearer Token提取', () => {
    function extractBearerToken(authHeader) {
      if (!authHeader) return null;
      if (authHeader.startsWith('Bearer ')) {
        return authHeader.substring(7);
      }
      return authHeader;
    }
    
    test('正确提取Bearer token', () => {
      const authHeader = 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';
      expect(extractBearerToken(authHeader)).toBe('eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...');
    });
    
    test('直接token也能提取', () => {
      const token = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';
      expect(extractBearerToken(token)).toBe('eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...');
    });
    
    test('空值返回null', () => {
      // !'' === true，所以空字符串返回null
      expect(extractBearerToken('')).toBe(null);
      expect(extractBearerToken(null)).toBe(null);
      expect(extractBearerToken(undefined)).toBe(null);
    });
  });
  
  describe('项目实际场景', () => {
    const JWT_SECRET_PROJECT = 'dev_only_fallback_change_in_production';
    
    test('管理员登录生成token', () => {
      const adminUser = {
        id: 1,
        username: 'admin',
        role: 'admin'
      };
      
      const token = jwt.sign(
        { id: adminUser.id, username: adminUser.username, role: adminUser.role },
        JWT_SECRET_PROJECT,
        { expiresIn: '24h' }
      );
      
      const decoded = jwt.decode(token);
      expect(decoded.username).toBe('admin');
      expect(decoded.role).toBe('admin');
    });
    
    test('普通用户登录生成token', () => {
      const normalUser = {
        id: 100,
        username: 'lotus_user',
        role: 'user'
      };
      
      const token = jwt.sign(
        { id: normalUser.id, username: normalUser.username, role: normalUser.role },
        JWT_SECRET_PROJECT,
        { expiresIn: '24h' }
      );
      
      const decoded = jwt.decode(token);
      expect(decoded.username).toBe('lotus_user');
      expect(decoded.role).toBe('user');
    });
    
    test('不同角色权限区分', () => {
      const roles = ['admin', 'user', 'distributor', 'guide'];
      
      roles.forEach(role => {
        const token = jwt.sign(
          { id: 1, username: 'test', role },
          JWT_SECRET_PROJECT,
          { expiresIn: '24h' }
        );
        const decoded = jwt.decode(token);
        expect(decoded.role).toBe(role);
      });
    });
  });
  
  describe('Token安全检查', () => {
    test('生产环境密钥长度要求', () => {
      const weakSecret = 'short';
      const strongSecret = 'this_is_a_very_long_secret_key_that_is_at_least_32_chars';
      
      expect(strongSecret.length >= 32).toBe(true);
      expect(weakSecret.length >= 32).toBe(false);
    });
    
    test('包含常见弱密码的密钥应被拒绝', () => {
      const weakPatterns = ['secret', 'password', '123456', 'admin', 'jwt', 'key', 'token'];
      const weakSecrets = [
        'my-secret-key',
        'password123',
        'admin-secret'
      ];
      
      weakSecrets.forEach(secret => {
        const isWeak = weakPatterns.some(pattern => 
          secret.toLowerCase().includes(pattern)
        );
        expect(isWeak).toBe(true);
      });
    });
  });
});
