# 每周五定时任务配置

## 周报自动生成
```bash
# 每周五 18:00 生成周报
0 18 * * 5 cd /path/to/project && node generate-weekly-report.js
```

## 每日健康检查
```bash
# 每天 09:00 执行健康检查
0 9 * * * cd /path/to/project && node daily-health-check.js
```

## 性能巡检
```bash
# 每周一 09:00 执行性能巡检
0 9 * * 1 cd /path/to/project && node performance-weekly.js
```

## 备份验证
```bash
# 每天 08:00 验证备份
0 8 * * * cd /path/to/project && node backup-verify.js
```

## 告警检查
```bash
# 每5分钟 检查告警
*/5 * * * * cd /path/to/project && node alert-check.js
```

---

## 持续优化机制

### 每周
- 周五: 周报生成
- 周五: 团队复盘会
- 监控: 性能趋势

### 每月
- 第一周: 月度总结
- 第二周: 技术债务评估
- 第三周: 用户反馈分析
- 第四周: 下月规划

### 每季度
- 复盘会
- 目标调整
- 团队回顾

---

## 知识沉淀

所有报告自动保存到:
```
C:\Users\Administrator\tourist-admin\
├── 周报\         (每周)
├── 月报\         (每月)
├── 季度报\       (每季)
└── 年度报\       (每年)
```

---

_Last updated: 2026-04-02_
