/**
 * MySQL Read-Write Split Router Middleware
 * 读写分离路由中间件
 * 
 * 功能：
 * 1. 自动识别 SELECT/INSERT/UPDATE/DELETE/ALTER 等SQL类型
 * 2. 将读操作路由到从库（Slave）
 * 3. 将写操作路由到主库（Master）
 * 4. 支持关键业务强制读主库
 * 
 * 使用方式：
 * const rwRouter = require('./mysql-router');
 * const db = rwRouter.createConnectionPool(config);
 * 
 * // 普通查询 - 自动读写分离
 * const users = await db.query('SELECT * FROM users');
 * 
 * // 关键业务读主库
 * const order = await db.query('SELECT * FROM orders WHERE id = ?', { forceMaster: true });
 */

const mysql = require('mysql2/promise');

// 读写分离配置
const RW_CONFIG = {
    master: {
        host: process.env.MASTER_DB_HOST || '192.168.1.5',
        port: parseInt(process.env.MASTER_DB_PORT || '3306'),
        user: process.env.MASTER_DB_USER || 'root',
        password: process.env.MASTER_DB_PASSWORD || 'Tourist2024!',
        database: process.env.MASTER_DB_NAME || 'weiqing',
        waitForConnections: true,
        connectionLimit: 10,
        queueLimit: 0
    },
    slave: {
        // 从库配置（等服务器扩容后配置）
        host: process.env.SLAVE_DB_HOST || '192.168.1.5',  // 暂时指向主库
        port: parseInt(process.env.SLAVE_DB_PORT || '3306'),
        user: process.env.SLAVE_DB_USER || 'root',
        password: process.env.SLAVE_DB_PASSWORD || 'Tourist2024!',
        database: process.env.SLAVE_DB_NAME || 'weiqing',
        waitForConnections: true,
        connectionLimit: 10,
        queueLimit: 0
    },
    // 是否启用读写分离（单服务器时关闭）
    enableRW: process.env.ENABLE_RW_SPLIT !== 'true',
    // 读操作路由到从库的延迟阈值（毫秒），超过则读主库
    slaveLagThreshold: 1000
};

// SQL类型识别正则
const SQL_PATTERNS = {
    write: /^\s*(INSERT|UPDATE|DELETE|ALTER|CREATE|DROP|TRUNCATE|REPLACE)/i,
    select: /^\s*SELECT/i,
    ddl: /^\s*(CREATE|ALTER|DROP)/i,
    set: /^\s*SET/i,
    show: /^\s*SHOW/i,
    describe: /^\s*(DESCRIBE|DESC|EXPLAIN)/i,
    use: /^\s*USE/i,
    begin: /^\s*(BEGIN|START\s+TRANSACTION)/i,
    commit: /^\s*(COMMIT|ROLLBACK)/i
};

/**
 * 判断SQL类型
 * @param {string} sql 
 * @returns {string} 'read' | 'write' | 'ddl' | 'set' | 'other'
 */
function classifySQL(sql) {
    const trimmed = sql.trim();
    
    if (SQL_PATTERNS.write.test(trimmed)) {
        return 'write';
    }
    if (SQL_PATTERNS.select.test(trimmed)) {
        return 'read';
    }
    if (SQL_PATTERNS.ddl.test(trimmed)) {
        return 'ddl';
    }
    if (SQL_PATTERNS.set.test(trimmed)) {
        return 'set';
    }
    if (SQL_PATTERNS.show.test(trimmed) || SQL_PATTERNS.describe.test(trimmed)) {
        return 'read';
    }
    if (SQL_PATTERNS.begin.test(trimmed) || SQL_PATTERNS.commit.test(trimmed)) {
        return 'write';
    }
    if (SQL_PATTERNS.use.test(trimmed)) {
        return 'set';
    }
    
    return 'other';
}

/**
 * 判断是否为只读事务
 */
function isReadOnlyTransaction(options = {}) {
    return options.readOnly === true;
}

/**
 * 创建连接池管理器
 */
class MySQLRouter {
    constructor(config) {
        this.config = { ...RW_CONFIG, ...config };
        this.masterPool = null;
        this.slavePool = null;
        this.stats = {
            masterQueries: 0,
            slaveQueries: 0,
            readCount: 0,
            writeCount: 0
        };
    }

    async initialize() {
        try {
            this.masterPool = mysql.createPool(this.config.master);
            this.slavePool = mysql.createPool(this.config.slave);
            
            // 测试连接
            await this.masterPool.query('SELECT 1');
            await this.slavePool.query('SELECT 1');
            
            console.log('[MySQL Router] 读写分离初始化成功');
            console.log(`[MySQL Router] 主库: ${this.config.master.host}:${this.config.master.port}`);
            console.log(`[MySQL Router] 从库: ${this.config.slave.host}:${this.config.slave.port}`);
            console.log(`[MySQL Router] 读写分离: ${this.config.enableRW ? '启用' : '禁用'}`);
        } catch (error) {
            console.error('[MySQL Router] 初始化失败:', error.message);
            // 单服务器模式：主从都指向同一台
            this.slavePool = this.masterPool;
            this.config.enableRW = false;
        }
    }

    /**
     * 获取连接
     * @param {string} type - 'master' | 'slave'
     */
    async getConnection(type = 'master') {
        if (!this.config.enableRW || type === 'master') {
            return this.masterPool.getConnection();
        }
        return this.slavePool.getConnection();
    }

    /**
     * 执行查询
     * @param {string} sql 
     * @param {array|object} params 
     * @param {object} options - { forceMaster, readOnly, transaction }
     */
    async query(sql, params = [], options = {}) {
        const sqlType = classifySQL(sql);
        const isRead = sqlType === 'read';
        
        // 决定路由目标
        let target = 'master';
        
        if (this.config.enableRW && isRead && !options.forceMaster) {
            target = 'slave';
            this.stats.slaveQueries++;
            this.stats.readCount++;
        } else {
            target = 'master';
            this.stats.masterQueries++;
            if (isRead) {
                this.stats.readCount++;
            } else {
                this.stats.writeCount++;
            }
        }

        try {
            const pool = target === 'master' ? this.masterPool : this.slavePool;
            const [rows, fields] = await pool.query(sql, params);
            return rows;
        } catch (error) {
            console.error(`[MySQL Router] 查询失败 [${target}]:`, error.message);
            throw error;
        }
    }

    /**
     * 执行事务（始终在主库）
     */
    async transaction(callback) {
        const connection = await this.masterPool.getConnection();
        await connection.beginTransaction();
        
        try {
            const result = await callback(connection);
            await connection.commit();
            return result;
        } catch (error) {
            await connection.rollback();
            throw error;
        } finally {
            connection.release();
        }
    }

    /**
     * 获取路由统计
     */
    getStats() {
        const total = this.stats.masterQueries + this.stats.slaveQueries;
        const slaveRatio = total > 0 ? ((this.stats.slaveQueries / total) * 100).toFixed(1) : 0;
        
        return {
            ...this.stats,
            total,
            slaveRatio: `${slaveRatio}%`,
            enableRW: this.config.enableRW
        };
    }

    async close() {
        if (this.masterPool) await this.masterPool.end();
        if (this.slavePool && this.slavePool !== this.masterPool) {
            await this.slavePool.end();
        }
    }
}

// 关键业务列表 - 这些表强制读主库
const CRITICAL_TABLES = [
    'orders',           # 订单（下单后立即查询订单状态）
    'payments',         # 支付（支付结果立即回调）
    'users',            # 用户（注册后立即登录）
    'inventory',        # 库存（扣库存操作）
    'coupons'           # 优惠券（发放后立即使用）
];

// 需要强制读主库的场景
function shouldForceMaster(sql) {
    const tableMatch = sql.match(/FROM\s+`?(\w+)`?/i) || sql.match(/UPDATE\s+`?(\w+)`?/i);
    if (tableMatch) {
        const table = tableMatch[1].toLowerCase();
        return CRITICAL_TABLES.includes(table);
    }
    return false;
}

// 导出
module.exports = {
    createRouter: (config) => new MySQLRouter(config),
    classifySQL,
    CRITICAL_TABLES,
    shouldForceMaster,
    RW_CONFIG
};
