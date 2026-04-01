/**
 * AI模块异常处理中间件
 * 提供AI服务的降级方案
 */

/**
 * AI聊天异常处理中间件
 * 当AI服务不可用时，返回友好的降级响应
 */
function aiChatErrorHandler(err, req, res, next) {
  console.error('AI聊天服务异常:', err);

  // AI服务异常时返回降级响应
  res.json({
    code: 0,
    data: {
      message: '抱歉，AI服务暂时繁忙，请稍后再试。',
      fallback: true,
      timestamp: new Date().toISOString()
    }
  });
}

/**
 * AI推荐异常处理中间件
 * 当推荐服务不可用时，返回热门内容作为降级
 */
async function aiRecommendFallback(req, res, next) {
  try {
    // 继续执行正常的推荐逻辑
    next();
  } catch (err) {
    console.error('AI推荐服务异常，降级到热门推荐:', err);

    // 降级返回热门内容
    try {
      const { query } = require('../db/database');
      const { type = 'attractions' } = req.query;

      let itemTable = 'attractions';
      if (type === 'hotels') itemTable = 'hotels';
      else if (type === 'restaurants') itemTable = 'restaurants';

      const rows = await query(
        `SELECT id, name, location, rating, price, images, latitude, longitude
         FROM ${itemTable}
         WHERE status = 'active'
         ORDER BY rating DESC, reviews DESC
         LIMIT 10`
      );

      rows.forEach(row => {
        if (row.images && typeof row.images === 'string') {
          try { row.images = JSON.parse(row.images); } catch { row.images = []; }
        }
        if (Array.isArray(row.images) && row.images.length > 0) {
          row.cover = row.images[0];
        } else {
          row.cover = '';
        }
      });

      res.json({
        code: 0,
        data: {
          list: rows,
          total: rows.length,
          source: 'hot',
          fallback: true
        }
      });
    } catch (dbErr) {
      console.error('降级推荐也失败:', dbErr);
      res.status(500).json({ code: 500, message: '推荐服务异常' });
    }
  }
}

/**
 * 语音导览异常处理中间件
 */
function audioGuideErrorHandler(err, req, res, next) {
  console.error('语音导览服务异常:', err);

  res.json({
    code: 0,
    data: {
      fallback: true,
      list: [],
      message: '语音导览服务暂时不可用'
    }
  });
}

module.exports = {
  aiChatErrorHandler,
  aiRecommendFallback,
  audioGuideErrorHandler
};
