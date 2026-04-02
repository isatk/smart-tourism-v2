const automator = require('C:\\Users\\Administrator\\AppData\\Roaming\\npm\\node_modules\\miniprogram-automator');

async function test() {
  console.log('尝试连接微信开发者工具...');
  
  let device;
  try {
    // 连接设备
    device = await automator.connect({
      port: 9420,
      // 或者通过项目路径打开
      projectPath: 'C:\\Users\\Administrator\\tourist-admin\\tourist-app'
    });
    console.log('连接成功!');
    
    // 获取当前页面
    const page = await device.currentPage();
    console.log('当前页面:', page.path);
    
    // 截图
    await page.screenshot({ path: 'C:\\Users\\Administrator\\tourist-admin\\test\\screenshots\\miniprogram\\home.png' });
    console.log('截图已保存');
    
    await device.close();
    console.log('测试完成');
  } catch (e) {
    console.error('连接失败:', e.message);
    console.log('请确保:');
    console.log('1. 微信开发者工具已打开');
    console.log('2. 设置 → 安全设置 → 开启服务端口');
    process.exit(1);
  }
}

test();
