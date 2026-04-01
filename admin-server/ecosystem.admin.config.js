module.exports = {
  apps: [{
    name: 'admin-api',
    script: './src/app.js',
    cwd: '/var/www/tourist-admin/admin-server',
    env: {
      NODE_ENV: 'production',
      PORT: 3000,
      DB_HOST: 'localhost',
      DB_USER: 'tourist',
      DB_PASSWORD: 'Tourist2026!@#',
      DB_NAME: 'tourist_db',
      JWT_SECRET: 'X9Km8NvL2Qp5Rs7Yt3Uw6Zx0Lc1Jv4Bh5',
      WX_APPID: 'wx4b36de77030c3fc7',
      ALLOWED_ORIGINS: 'http://localhost:8080,http://localhost:3000,http://49.234.51.136'
    }
  }]
};
