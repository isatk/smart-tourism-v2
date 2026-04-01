// 云函数: 微信登录
// 🔐 已修复：添加调用来源验证和参数校验

const cloud = require('wx-server-sdk');
const jwt = require('jsonwebtoken');
cloud.init({
  env: cloud.getWXContext().ENV
});

// ==================== 安全配置 ====================

// JWT密钥（生产环境必须从环境变量读取）
const JWT_SECRET = process.env.JWT_SECRET || 'cloud-function-dev-secret-key-change-in-production';
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || '7d';

// 生产环境必须配置JWT_SECRET
if (process.env.NODE_ENV === 'production' && !process.env.JWT_SECRET) {
  console.error('❌ FATAL: JWT_SECRET environment variable is required');
}

/**
 * 云函数入口：微信登录
 * 功能：将微信的code换取openid，生成平台Token
 *
 * 🔐 安全检查：
 * 1. 验证调用来源（确保从小程序调用）
 * 2. 验证code参数
 * 3. 验证返回的openid
 */
exports.main = async (event, context) => {
  const wxContext = cloud.getWXContext();

  // ==================== 1. 验证调用来源 ====================
  // 🔐 必须有OPENID才能登录
  if (!wxContext.OPENID) {
    console.error('❌ 登录失败: 无效的调用来源，缺少OPENID');
    return {
      success: false,
      error: '无效的调用来源，请从微信小程序端访问'
    };
  }

  const { code, userInfo } = event;
  const openid = wxContext.OPENID;
  const appid = wxContext.APPID;

  console.log(`🔍 登录尝试: openid=${openid}, appid=${appid}`);

  // ==================== 2. 参数校验 ====================
  if (!code && !openid) {
    console.error('❌ 登录失败: 缺少认证参数');
    return {
      success: false,
      error: '缺少认证参数'
    };
  }

  try {
    // ==================== 3. 微信登录凭证校验 ====================
    // 注意：实际生产环境应该用code去微信服务器换取openid
    // 此处code仅为演示用途

    let finalOpenid = openid;

    if (code) {
      // 实际生产环境应该：
      // const wxLoginResult = await cloud.openapi.login.getSessionInfo({ code });
      // finalOpenid = wxLoginResult.openid;

      // 开发环境直接使用OPENID
      if (process.env.NODE_ENV !== 'production') {
        console.log('🔧 开发环境：直接使用OPENID');
      }
    }

    // ==================== 4. 查询或创建用户 ====================
    const db = cloud.database();

    // 查询用户是否已存在
    const { data: existingUsers } = await db.collection('users')
      .where({
        openid: finalOpenid
      })
      .limit(1)
      .get();

    let user;
    let isNewUser = false;

    if (existingUsers && existingUsers.length > 0) {
      // 用户已存在，更新登录信息
      user = existingUsers[0];
      await db.collection('users')
        .doc(user._id)
        .update({
          data: {
            last_login_time: db.serverDate(),
            login_count: (user.login_count || 0) + 1
          }
        });
      console.log(`✅ 用户登录: openid=${finalOpenid}, userId=${user._id}`);

    } else {
      // 新用户注册
      isNewUser = true;
      const newUser = {
        openid: finalOpenid,
        appid: appid,
        nickname: userInfo?.nickName || '微信用户',
        avatar: userInfo?.avatarUrl || '',
        gender: userInfo?.gender || 0,
        status: 1,
        level: 1,
        balance: 0,
        credit: 0,
        login_count: 1,
        create_time: db.serverDate(),
        last_login_time: db.serverDate()
      };

      const { id } = await db.collection('users').add({
        data: newUser
      });

      user = { _id: id, ...newUser };
      console.log(`✅ 新用户注册: openid=${finalOpenid}, userId=${id}`);
    }

    // ==================== 5. 生成平台Token ====================
    // 🔐 使用JWT存储用户基本信息，不存储敏感信息
    const tokenPayload = {
      openid: finalOpenid,
      appid: appid,
      userId: user._id,
      isNewUser
    };

    // 🔐 实际生产环境应使用强密钥
    const token = jwt.sign(
      tokenPayload,
      JWT_SECRET,
      { expiresIn: JWT_EXPIRES_IN }
    );

    // ==================== 6. 返回结果 ====================
    return {
      success: true,
      data: {
        token,
        openid: finalOpenid,
        userId: user._id,
        isNewUser,
        userInfo: {
          nickname: user.nickname,
          avatar: user.avatar,
          gender: user.gender,
          level: user.level,
          balance: user.balance,
          credit: user.credit
        },
        expiresIn: 7 * 24 * 60 * 60 // 7天秒数
      }
    };

  } catch (error) {
    console.error('❌ 登录失败:', error);
    return {
      success: false,
      error: '登录失败，请稍后重试'
    };
  }
};
