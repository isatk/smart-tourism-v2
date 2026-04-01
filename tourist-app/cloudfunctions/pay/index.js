// 云函数: 支付发起
// 🔐 已修复：必须验证订单、金额、调用者身份

const cloud = require('wx-server-sdk');
cloud.init({
  env: cloud.getWXContext().ENV
});

/**
 * 支付发起云函数
 * 🔐 安全检查：
 * 1. 验证调用者身份（必须已登录）
 * 2. 验证订单归属（订单必须属于调用者）
 * 3. 验证订单状态（必须是pending状态）
 * 4. 强制使用数据库金额（不允许前端传入金额）
 */
exports.main = async (event, context) => {
  const wxContext = cloud.getWXContext();
  const { orderId } = event;

  // ==================== 1. 验证调用者身份 ====================
  // 必须有OPENID才能发起支付
  if (!wxContext.OPENID) {
    console.error('❌ 支付失败: 无效的调用来源，缺少OPENID');
    return {
      success: false,
      error: '无效的调用来源'
    };
  }

  const openid = wxContext.OPENID;

  // ==================== 2. 参数校验 ====================
  if (!orderId) {
    console.error('❌ 支付失败: 缺少orderId参数');
    return {
      success: false,
      error: '缺少订单参数'
    };
  }

  // 验证orderId格式（防止SQL注入）
  if (typeof orderId !== 'string' && typeof orderId !== 'number') {
    console.error('❌ 支付失败: orderId格式错误');
    return {
      success: false,
      error: '参数格式错误'
    };
  }

  try {
    const db = cloud.database();

    // ==================== 3. 查询订单并验证 ====================
    console.log(`🔍 查询订单: ${orderId}, openid: ${openid}`);

    const { data: order } = await db.collection('orders')
      .doc(orderId)
      .get();

    // 订单不存在
    if (!order) {
      console.error(`❌ 支付失败: 订单不存在, orderId: ${orderId}`);
      return {
        success: false,
        error: '订单不存在'
      };
    }

    // ==================== 4. 验证订单归属 ====================
    // 🔐 订单必须属于当前登录用户
    if (order.user_openid !== openid) {
      console.error(`❌ 支付失败: 订单不属于当前用户, order.openid=${order.user_openid}, caller.openid=${openid}`);
      return {
        success: false,
        error: '无权操作此订单'
      };
    }

    // ==================== 5. 验证订单状态 ====================
    if (order.status !== 'pending') {
      console.error(`❌ 支付失败: 订单状态不允许支付, status=${order.status}`);
      return {
        success: false,
        error: `当前订单状态"${order.status}"不允许支付`
      };
    }

    // ==================== 6. 验证金额（强制使用数据库金额） ====================
    // 🔐 绝对不允许使用前端传入的金额，必须用数据库中的金额
    const totalFee = Math.round(Number(order.total_price) * 100); // 转换为分

    if (!totalFee || totalFee <= 0) {
      console.error(`❌ 支付失败: 订单金额异常, totalFee=${totalFee}`);
      return {
        success: false,
        error: '订单金额异常'
      };
    }

    // 金额合理性检查（单笔不超过10万元）
    if (totalFee > 100000000) {
      console.error(`❌ 支付失败: 金额超出限制, totalFee=${totalFee}`);
      return {
        success: false,
        error: '金额超出限制'
      };
    }

    // ==================== 7. 构建支付参数 ====================
    // 生成支付订单号（使用平台订单号，防止微信支付回调伪造）
    const payOrderNo = 'WX' + Date.now() + Math.random().toString(36).substr(2, 8).toUpperCase();

    // 更新订单的微信支付订单号
    await db.collection('orders')
      .doc(orderId)
      .update({
        data: {
          wx_pay_order_no: payOrderNo,
          pay_status: 'pending',
          update_time: db.serverDate()
        }
      });

    // ==================== 8. 调用微信支付 ====================
    // 注意：实际生产环境中需要使用商户号配置
    const payConfig = {
      totalFee, // 🔐 强制使用数据库金额
      body: order.item_name || '智慧旅游订单',
      outTradeNo: payOrderNo,
      openid,
      notifyUrl: process.env.WX_PAY_NOTIFY_URL || 'https://api.yourdomain.com/api/pay/notify'
    };

    console.log(`💰 发起支付: orderId=${orderId}, totalFee=${totalFee}, payOrderNo=${payOrderNo}`);

    // 实际调用微信支付统一下单
    // const payment = await cloud.cloudPay({
    //   ...payConfig
    // });

    // 🔐 演示环境返回模拟支付参数
    // 实际生产环境取消下面这行的注释
    /*
    const payment = await cloud.cloudPay({
      totalFee,
      body: payConfig.body,
      outTradeNo: payConfig.outTradeNo,
      openid,
      notifyUrl: payConfig.notifyUrl
    });
    */

    // 返回支付参数给小程序
    const paymentParams = {
      timeStamp: String(Math.floor(Date.now() / 1000)),
      nonceStr: Math.random().toString(36).substr(2, 16),
      package: `prepay_id=${payOrderNo}`, // 实际生产环境应为真实prepay_id
      signType: 'MD5'
    };

    console.log(`✅ 支付参数已生成: orderId=${orderId}, payOrderNo=${payOrderNo}`);

    return {
      success: true,
      data: {
        orderId: orderId,
        payOrderNo: payOrderNo,
        payment: paymentParams
      }
    };

  } catch (error) {
    console.error('❌ 支付发起失败:', error);
    return {
      success: false,
      error: '支付发起失败，请稍后重试'
    };
  }
};
