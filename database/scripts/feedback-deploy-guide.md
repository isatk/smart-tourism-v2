# 用户反馈闭环管理体系 - 部署指南

> 项目：智慧旅游综合服务平台
> 服务器：192.168.1.5
> 数据库：weiqing
> 版本：V1.0
> 日期：2026-04-02

---

## 📁 文件清单

### 本地文档 (`C:\Users\Administrator\tourist-admin\用户反馈体系\`)
| 文件 | 说明 |
|------|------|
| 第一阶段-多渠道收集方案.md | 反馈渠道设计文档 |
| 第二阶段-快速响应机制.md | 响应机制与SLA配置 |
| 反馈分类打标系统设计.md | 分类算法与关键词配置 |
| 自动回复配置方案.md | FAQ规则与回复模板 |

### 服务器脚本 (`/data/feedback/scripts/`)
| 脚本 | 功能 |
|------|------|
| feedback-collector.sh | 从各渠道收集反馈 |
| feedback-classifier.sh | 自动分类与优先级评估 |
| feedback-auto-reply.sh | 自动回复与FAQ匹配 |
| feedback-processor.sh | 问题分配与升级处理 |
| feedback-notifier.sh | 状态通知与满意度回访 |

### 数据库脚本 (`database/scripts/`)
| 文件 | 说明 |
|------|------|
| feedback-schema.sql | 完整表结构与初始化数据 |

---

## 🚀 部署步骤

### 步骤1：数据库部署
```bash
# 登录MySQL
mysql -h 192.168.1.5 -u root -p weiqing

# 执行数据库脚本
source feedback-schema.sql
```

### 步骤2：服务器目录创建
```bash
# 在192.168.1.5服务器执行
ssh root@192.168.1.5

mkdir -p /data/feedback/{logs,queue,processed,locks,scripts}
chmod 755 /data/feedback/scripts/*.sh
```

### 步骤3：脚本上传
```bash
# 从本地上传脚本到服务器
scp feedback-*.sh root@192.168.1.5:/data/feedback/scripts/
```

### 步骤4：配置API地址
编辑各脚本顶部的配置项：
```bash
API_BASE="http://192.168.1.5:3000"
DINGTALK_WEBHOOK="https://oapi.dingtalk.com/robot/send?access_token=xxx"
```

### 步骤5：配置定时任务
```bash
# 编辑crontab
crontab -e

# 每5分钟收集反馈
*/5 * * * * /data/feedback/scripts/feedback-collector.sh

# 每5分钟分类
*/5 * * * * /data/feedback/scripts/feedback-classifier.sh

# 每5分钟自动回复
*/5 * * * * /data/feedback/scripts/feedback-auto-reply.sh

# 每10分钟处理升级
*/10 * * * * /data/feedback/scripts/feedback-processor.sh

# 每15分钟发送通知
*/15 * * * * /data/feedback/scripts/feedback-notifier.sh
```

---

## 📊 数据库表结构

| 表名 | 说明 |
|------|------|
| feedback | 用户反馈主表 |
| feedback_reply | 回复记录表 |
| feedback_category | 分类关键词表 |
| feedback_satisfaction | 满意度评价表 |
| feedback_reply_template | 回复模板表 |
| feedback_faq_rule | FAQ规则表 |

---

## 🔑 核心API端点

| 端点 | 方法 | 说明 |
|------|------|------|
| /api/feedback/create | POST | 创建反馈 |
| /api/feedback/:id/classify | PUT | 更新分类 |
| /api/feedback/:id/reply | POST | 发送回复 |
| /api/feedback/:id/escalate | POST | 升级反馈 |
| /api/feedback/:id/assign | PUT | 分配处理人 |
| /api/feedback/stats/daily | GET | 日统计 |
| /api/feedback/stats/weekly | GET | 周统计 |

---

## ⚠️ 注意事项

1. **SSH连接问题**：当前无法通过SSH连接到192.168.1.5，需手动上传脚本
2. **钉钉Webhook**：需要配置实际的钉钉机器人webhook地址
3. **短信服务**：需对接实际短信服务商
4. **权限配置**：确保MySQL用户有feedback相关表的读写权限

---

## 📝 下一步工作

| 阶段 | 内容 | 状态 |
|------|------|------|
| 第三阶段 | 数据分析与报表系统 | 待启动 |
| 第四阶段 | 用户画像与精准回复 | 待启动 |
| 第五阶段 | 机器学习分类模型 | 待启动 |
