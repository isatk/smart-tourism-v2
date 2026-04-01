const express = require('express');
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// 安全：上传目录限制在uploads文件夹内
const uploadDir = path.join(__dirname, '../../uploads');
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

// 安全：生成安全的文件名
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    // 只保留安全的字符，移除原文件名中的路径
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    const ext = path.extname(file.originalname).toLowerCase();
    // 防止路径穿越攻击
    const safeExt = ['.jpg', '.jpeg', '.png', '.gif', '.webp'].includes(ext) ? ext : '.jpg';
    cb(null, uniqueSuffix + safeExt);
  }
});

// 安全：文件类型过滤
const fileFilter = (req, file, cb) => {
  const allowedTypes = ['image/jpeg', 'image/jpg', 'image/png', 'image/gif', 'image/webp'];
  if (allowedTypes.includes(file.mimetype)) {
    cb(null, true);
  } else {
    cb(new Error('只支持 JPG、PNG、GIF、WebP 格式图片'), false);
  }
};

// 安全：文件大小限制
const upload = multer({
  storage,
  fileFilter,
  limits: { 
    fileSize: 5 * 1024 * 1024, // 5MB
    fieldSize: 5 * 1024 * 1024
  }
});

router.post('/upload', (req, res, next) => {
  authMiddleware(req, res, (err) => {
    if (err) {
      return res.status(401).json({ code: 401, message: '未登录或登录已过期' });
    }
    next();
  });
}, upload.single('image'), (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ code: 400, message: '请选择图片文件' });
    }
    
    const imageUrl = `/uploads/${req.file.filename}`;
    res.json({
      code: 0,
      message: '上传成功',
      data: {
        url: imageUrl,
        filename: req.file.filename,
        originalname: req.file.originalname,
        size: req.file.size
      }
    });
  } catch (error) {
    console.error('上传失败:', error);
    res.status(500).json({ code: 500, message: '上传失败' });
  }
});

router.post('/upload-multiple', upload.array('images', 10), (req, res) => {
  try {
    if (!req.files || req.files.length === 0) {
      return res.status(400).json({ code: 400, message: '请选择图片文件' });
    }
    
    const files = req.files.map(file => ({
      url: `/uploads/${file.filename}`,
      filename: file.filename,
      originalname: file.originalname,
      size: file.size
    }));
    
    res.json({
      code: 0,
      message: '上传成功',
      data: files
    });
  } catch (error) {
    console.error('上传失败:', error);
    res.status(500).json({ code: 500, message: '上传失败' });
  }
});

router.get('/list', (req, res) => {
  try {
    const { type, page = 1, pageSize = 20 } = req.query;
    
    if (!fs.existsSync(uploadDir)) {
      return res.json({ code: 0, data: { list: [], total: 0 } });
    }
    
    let files = fs.readdirSync(uploadDir)
      .filter(f => {
        const ext = path.extname(f).toLowerCase();
        return ['.jpg', '.jpeg', '.png', '.gif', '.webp'].includes(ext);
      })
      .map(f => {
        const stats = fs.statSync(path.join(uploadDir, f));
        return {
          filename: f,
          url: `/uploads/${f}`,
          size: stats.size,
          created: stats.birthtime
        };
      })
      .sort((a, b) => new Date(b.created) - new Date(a.created));
    
    if (type) {
      files = files.filter(f => f.filename.includes(type));
    }
    
    const total = files.length;
    const start = (parseInt(page) - 1) * parseInt(pageSize);
    const list = files.slice(start, start + parseInt(pageSize));
    
    res.json({ code: 0, data: { list, total } });
  } catch (error) {
    console.error('获取文件列表失败:', error);
    res.status(500).json({ code: 500, message: '获取文件列表失败' });
  }
});

router.delete('/:filename', (req, res) => {
  try {
    const { filename } = req.params;
    
    // 安全：防止路径穿越攻击
    if (filename.includes('..') || filename.includes('/') || filename.includes('\\')) {
      return res.status(400).json({ code: 400, message: '无效的文件名' });
    }
    
    const filePath = path.join(uploadDir, filename);
    
    // 安全：确保文件在允许的目录内
    if (!filePath.startsWith(uploadDir)) {
      return res.status(400).json({ code: 400, message: '无效的文件路径' });
    }
    
    if (!fs.existsSync(filePath)) {
      return res.status(404).json({ code: 404, message: '文件不存在' });
    }
    
    fs.unlinkSync(filePath);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    console.error('删除失败:', error);
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

module.exports = router;
