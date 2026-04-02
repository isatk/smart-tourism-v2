/**
 * 密码加密验证单元测试
 * 测试bcryptjs加密解密功能
 */
const bcrypt = require('bcryptjs');

describe('密码加密验证', () => {
  
  describe('bcrypt.hashSync()', () => {
    test('密码应被正确加密为hash字符串', () => {
      const password = 'admin123';
      const hash = bcrypt.hashSync(password, 10);
      
      expect(hash).toBeDefined();
      expect(typeof hash).toBe('string');
      expect(hash.length).toBeGreaterThan(50);
      expect(hash).not.toBe(password);
    });
    
    test('相同密码每次应生成不同的hash（盐值不同）', () => {
      const password = 'testPassword123';
      const hash1 = bcrypt.hashSync(password, 10);
      const hash2 = bcrypt.hashSync(password, 10);
      
      expect(hash1).not.toBe(hash2);
    });
    
    test('使用不同rounds生成的hash长度应一致', () => {
      const password = 'testPassword123';
      const hash10 = bcrypt.hashSync(password, 10);
      const hash12 = bcrypt.hashSync(password, 12);
      
      expect(hash10.length).toBe(hash12.length);
    });
  });
  
  describe('bcrypt.compareSync()', () => {
    test('正确密码应验证通过', () => {
      const password = 'admin123';
      const hash = bcrypt.hashSync(password, 10);
      
      expect(bcrypt.compareSync(password, hash)).toBe(true);
    });
    
    test('错误密码应验证失败', () => {
      const password = 'admin123';
      const hash = bcrypt.hashSync(password, 10);
      
      expect(bcrypt.compareSync('wrongPassword', hash)).toBe(false);
    });
    
    test('大小写敏感的密码应区分', () => {
      const password = 'Admin123';
      const hash = bcrypt.hashSync(password, 10);
      
      expect(bcrypt.compareSync('admin123', hash)).toBe(false);
      expect(bcrypt.compareSync('ADMIN123', hash)).toBe(false);
      expect(bcrypt.compareSync('Admin123', hash)).toBe(true);
    });
  });
  
  describe('密码强度验证', () => {
    function validatePasswordStrength(password) {
      const errors = [];
      if (password.length < 6) errors.push('密码长度不能少于6位');
      if (password.length > 32) errors.push('密码长度不能超过32位');
      if (!/[A-Za-z]/.test(password)) errors.push('密码必须包含字母');
      if (!/[0-9]/.test(password)) errors.push('密码必须包含数字');
      return { valid: errors.length === 0, errors };
    }
    
    test('强密码应验证通过', () => {
      const result = validatePasswordStrength('Admin123');
      expect(result.valid).toBe(true);
      expect(result.errors).toHaveLength(0);
    });
    
    test('纯数字密码应验证失败', () => {
      const result = validatePasswordStrength('12345678');
      expect(result.valid).toBe(false);
      expect(result.errors).toContain('密码必须包含字母');
    });
    
    test('纯字母密码应验证失败', () => {
      const result = validatePasswordStrength('abcdefgh');
      expect(result.valid).toBe(false);
      expect(result.errors).toContain('密码必须包含数字');
    });
    
    test('太短的密码应验证失败', () => {
      const result = validatePasswordStrength('Ab1');
      expect(result.valid).toBe(false);
      expect(result.errors).toContain('密码长度不能少于6位');
    });
    
    test('空密码应验证失败', () => {
      const result = validatePasswordStrength('');
      expect(result.valid).toBe(false);
      expect(result.errors.length).toBeGreaterThan(0);
    });
  });
  
  describe('实际项目密码场景', () => {
    const PROJECT_PASSWORDS = [
      { username: 'admin', password: 'admin123' },
      { username: 'test_user', password: 'TestPass456' },
      { username: 'lotus', password: 'SecureP@ss789' }
    ];
    
    test.each(PROJECT_PASSWORDS)('用户 $username 的密码应能正确加密和验证', ({ password }) => {
      const hash = bcrypt.hashSync(password, 12);
      expect(bcrypt.compareSync(password, hash)).toBe(true);
      expect(bcrypt.compareSync(password + 'x', hash)).toBe(false);
    });
  });
});
