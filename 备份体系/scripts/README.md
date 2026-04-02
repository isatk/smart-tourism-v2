# 备份脚本 README

## 目录结构

```
/data/backup/
├── full/                      # 全量备份
│   ├── daily/               # 每日全量备份
│   ├── weekly/              # 每周全量备份
│   └── xtrabackup/          # XtraBackup物理备份
├── incremental/              # 增量备份
├── binlog/                   # binlog备份
├── remote/                   # 异地备份
├── scripts/                  # 备份脚本
│   ├── daily_full_backup.sh
│   ├── weekly_full_backup.sh
│   ├── xtrabackup_full.sh
│   ├── hourly_incremental.sh
│   ├── binlog_backup.sh
│   ├── realtime_sync.sh
│   ├── delayed_replication.sh
│   ├── restore_full.sh
│   ├── restore_incremental.sh
│   ├── restore_point_in_time.sh
│   ├── restore_single_table.sh
│   ├── restore_verify.sh
│   ├── backup_rotation.sh
│   ├── backup_verify.sh
│   ├── backup_status.sh
│   ├── backup_report.sh
│   ├── backup_monitor.sh
│   ├── backup_alert.sh
│   ├── backup_size_monitor.sh
│   └── crontab.conf
├── logs/                      # 备份日志
├── reports/                   # 备份报告
└── verify/                    # 恢复验证
```

## 脚本权限设置

所有脚本需要可执行权限:

```bash
chmod +x /data/backup/scripts/*.sh
```

## 快速开始

### 1. 部署脚本

```bash
# 创建目录
mkdir -p /data/backup/{full/{daily,weekly,xtrabackup},incremental,binlog,remote,scripts,logs,reports,verify,full/pre_restore}

# 复制脚本
cp *.sh /data/backup/scripts/

# 设置权限
chmod +x /data/backup/scripts/*.sh
```

### 2. 配置告警

编辑 `backup_alert.sh` 配置 Telegram 或邮件告警:

```bash
vi /data/backup/scripts/backup_alert.sh
```

### 3. 配置 Crontab

```bash
# 编辑crontab
crontab -e

# 粘贴 crontab.conf 中的内容
```

### 4. 手动测试

```bash
# 测试备份
/data/backup/scripts/daily_full_backup.sh

# 检查状态
/data/backup/scripts/backup_status.sh

# 检查告警配置
/data/backup/scripts/backup_alert.sh test
```

## 备份脚本使用说明

### 全量备份

```bash
# 每日全量备份
/data/backup/scripts/daily_full_backup.sh

# 每周全量备份
/data/backup/scripts/weekly_full_backup.sh

# XtraBackup物理备份
/data/backup/scripts/xtrabackup_full.sh
```

### 增量备份

```bash
# 每小时增量备份
/data/backup/scripts/hourly_incremental.sh

# binlog备份(每5分钟)
/data/backup/scripts/binlog_backup.sh
```

### 恢复操作

```bash
# 全量恢复
/data/backup/scripts/restore_full.sh latest
/data/backup/scripts/restore_full.sh /path/to/backup.sql.gz

# 增量恢复
/data/backup/scripts/restore_incremental.sh latest
/data/backup/scripts/restore_incremental.sh "2026-04-01 15:30:00"

# 时间点恢复
/data/backup/scripts/restore_point_in_time.sh "2026-04-01 14:25:00"

# 单表恢复
/data/backup/scripts/restore_single_table.sh latest wp_posts

# 验证备份
/data/backup/scripts/restore_verify.sh latest
```

### 管理操作

```bash
# 备份轮转
/data/backup/scripts/backup_rotation.sh

# 备份校验
/data/backup/scripts/backup_verify.sh

# 备份状态
/data/backup/scripts/backup_status.sh
/data/backup/scripts/backup_status.sh json

# 备份报告
/data/backup/scripts/backup_report.sh daily
/data/backup/scripts/backup_report.sh weekly
/data/backup/scripts/backup_report.sh monthly
```

### 监控操作

```bash
# 备份监控
/data/backup/scripts/backup_monitor.sh
/data/backup/scripts/backup_monitor.sh verbose
/data/backup/scripts/backup_monitor.sh continuous

# 备份大小监控
/data/backup/scripts/backup_size_monitor.sh
/data/backup/scripts/backup_size_monitor.sh stats

# 告警测试
/data/backup/scripts/backup_alert.sh test
/data/backup/scripts/backup_alert.sh status
```

## 异地同步

```bash
# 启动实时同步
/data/backup/scripts/realtime_sync.sh start

# 停止同步
/data/backup/scripts/realtime_sync.sh stop

# 查看状态
/data/backup/scripts/realtime_sync.sh status

# 手动同步
/data/backup/scripts/realtime_sync.sh sync
```

## 延迟备份

```bash
# 启动延迟备份
/data/backup/scripts/delayed_replication.sh start

# 停止
/data/backup/scripts/delayed_replication.sh stop

# 查看状态
/data/backup/scripts/delayed_replication.sh status

# 测试恢复
/data/backup/scripts/delayed_replication.sh test
```

## 备份保留策略

| 备份类型 | 保留天数 |
|----------|----------|
| 每日全量 | 30天 |
| 每周全量 | 90天 |
| XtraBackup | 7天 |
| 增量备份 | 7天 |
| binlog备份 | 7天 |
| 预恢复备份 | 7天 |
| 日志文件 | 30天 |

## 常见问题

### Q: 备份失败怎么办?

1. 检查MySQL服务状态
2. 检查磁盘空间
3. 查看备份日志: `/data/backup/logs/`
4. 测试告警: `/data/backup/scripts/backup_alert.sh test`

### Q: 如何恢复误删除的数据?

```bash
# 使用时间点恢复
/data/backup/scripts/restore_point_in_time.sh "2026-04-01 14:25:00"
```

### Q: 存储空间不足怎么办?

```bash
# 执行备份轮转清理
/data/backup/scripts/backup_rotation.sh

# 查看存储使用
/data/backup/scripts/backup_size_monitor.sh stats
```

## 监控检查清单

- [ ] MySQL服务运行正常
- [ ] 备份目录已创建
- [ ] 脚本已部署到 `/data/backup/scripts/`
- [ ] 脚本具有执行权限
- [ ] Crontab已配置
- [ ] 告警配置已完成
- [ ] 首次手动测试成功
- [ ] 恢复测试验证通过

## 恢复时间目标 (RTO)

| 场景 | RTO |
|------|-----|
| 全量恢复 | < 2小时 |
| 增量恢复 | < 30分钟 |
| 时间点恢复 | < 1小时 |
| 单表恢复 | < 10分钟 |

---

*文档更新时间: 2026-04-02*
