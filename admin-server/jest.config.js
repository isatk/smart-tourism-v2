/**
 * Jest配置 - 智慧旅游后台API测试框架
 */
module.exports = {
  testEnvironment: 'node',
  verbose: true,
  collectCoverage: true,
  coverageDirectory: '../test/report/coverage',
  coverageReporters: ['text', 'lcov', 'html', 'json-summary'],
  coveragePathIgnorePatterns: [
    '/node_modules/',
    '/test/'
  ],
  testMatch: [
    '**/test/**/*.test.js'
  ],
  testPathIgnorePatterns: [
    '/node_modules/'
  ],
  modulePathIgnorePatterns: [
    '<rootDir>/test/report/'
  ],
  setupFilesAfterEnv: ['<rootDir>/test/setup.js'],
  testTimeout: 15000,
  forceExit: true,
  clearMocks: true,
  restoreMocks: true,
  silent: false
};
