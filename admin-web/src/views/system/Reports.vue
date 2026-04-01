<template>
  <div class="reports">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>数据报表</span>
        </div>
      </template>

      <el-row :gutter="20" style="margin-bottom: 20px">
        <el-col :span="6" v-for="(item, index) in reportTypes" :key="index">
          <div class="report-type-card" :class="{ active: activeReport === item.type }" @click="activeReport = item.type">
            <div class="report-icon">{{ item.icon }}</div>
            <div class="report-name">{{ item.name }}</div>
            <div class="report-desc">{{ item.desc }}</div>
          </div>
        </el-col>
      </el-row>

      <el-card>
        <template #header>
          <div class="filter-bar">
            <span>{{ getReportName() }}报表</span>
            <div class="filter-actions">
              <el-date-picker
                v-model="dateRange"
                type="daterange"
                range-separator="至"
                start-placeholder="开始日期"
                end-placeholder="结束日期"
                style="width: 300px"
              />
              <el-button type="primary" @click="handleQuery">
                <el-icon><Search /></el-icon>查询
              </el-button>
              <el-button type="success" @click="handleExport">
                <el-icon><Download /></el-icon>导出Excel
              </el-button>
              <el-button type="info" @click="handlePrint">
                <el-icon><Printer /></el-icon>打印
              </el-button>
            </div>
          </div>
        </template>

        <!-- 订单报表 -->
        <el-table v-if="activeReport === 'orders'" :data="orderData" border stripe>
          <el-table-column prop="date" label="日期" width="120" />
          <el-table-column prop="totalOrders" label="订单总数" width="120" />
          <el-table-column prop="pendingOrders" label="待支付" width="100" />
          <el-table-column prop="paidOrders" label="已支付" width="100" />
          <el-table-column prop="completedOrders" label="已完成" width="100" />
          <el-table-column prop="refundOrders" label="已退款" width="100" />
          <el-table-column prop="totalAmount" label="总金额" width="120">
            <template #default="{ row }">
              <span style="color: #F56C6C; font-weight: bold">¥{{ row.totalAmount }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="refundAmount" label="退款金额" width="120">
            <template #default="{ row }">
              <span style="color: #909399">¥{{ row.refundAmount }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="netAmount" label="净收入" width="120">
            <template #default="{ row }">
              <span style="color: #67C23A; font-weight: bold">¥{{ row.netAmount }}</span>
            </template>
          </el-table-column>
        </el-table>

        <!-- 用户报表 -->
        <el-table v-if="activeReport === 'users'" :data="userData" border stripe>
          <el-table-column prop="date" label="日期" width="120" />
          <el-table-column prop="totalUsers" label="总用户数" width="120" />
          <el-table-column prop="newUsers" label="新增用户" width="120" />
          <el-table-column prop="activeUsers" label="活跃用户" width="120" />
          <el-table-column prop="orderUsers" label="下单用户" width="120" />
          <el-table-column prop="retentionRate" label="留存率" width="100">
            <template #default="{ row }">
              <span style="color: #67C23A">{{ row.retentionRate }}%</span>
            </template>
          </el-table-column>
        </el-table>

        <!-- 景点报表 -->
        <el-table v-if="activeReport === 'attractions'" :data="attractionData" border stripe>
          <el-table-column prop="name" label="景点名称" min-width="150" />
          <el-table-column prop="visits" label="访问量" width="120" />
          <el-table-column prop="orders" label="订单数" width="100" />
          <el-table-column prop="tickets" label="售出门票" width="100" />
          <el-table-column prop="revenue" label="营收" width="120">
            <template #default="{ row }">
              <span style="color: #F56C6C; font-weight: bold">¥{{ row.revenue }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="rating" label="评分" width="100">
            <template #default="{ row }">
              <el-rate v-model="row.rating" disabled text-color="#ff9900" />
            </template>
          </el-table-column>
        </el-table>

        <!-- 营收报表 -->
        <div v-if="activeReport === 'revenue'">
          <el-row :gutter="20" style="margin-bottom: 20px">
            <el-col :span="6">
              <el-statistic title="总收入" :value="revenueStats.total">
                <template #suffix>
                  <span style="font-size: 16px">元</span>
                </template>
              </el-statistic>
            </el-col>
            <el-col :span="6">
              <el-statistic title="门票收入" :value="revenueStats.attraction">
                <template #suffix>
                  <span style="font-size: 16px">元</span>
                </template>
              </el-statistic>
            </el-col>
            <el-col :span="6">
              <el-statistic title="酒店收入" :value="revenueStats.hotel">
                <template #suffix>
                  <span style="font-size: 16px">元</span>
                </template>
              </el-statistic>
            </el-col>
            <el-col :span="6">
              <el-statistic title="餐饮收入" :value="revenueStats.restaurant">
                <template #suffix>
                  <span style="font-size: 16px">元</span>
                </template>
              </el-statistic>
            </el-col>
          </el-row>
          <div ref="revenueChartRef" style="width: 100%; height: 400px"></div>
        </div>
      </el-card>
    </el-card>
  </div>
</template>

<script>
import { ref, reactive, onMounted, onUnmounted, watch } from 'vue';
import { ElMessage } from 'element-plus';

export default {
  name: 'Reports',
  setup() {
    const activeReport = ref('orders');
    const dateRange = ref([]);
    const revenueChartRef = ref(null);
    let revenueChart = null;

    const reportTypes = [
      { type: 'orders', name: '订单报表', icon: '📋', desc: '订单数据统计' },
      { type: 'users', name: '用户报表', icon: '👥', desc: '用户数据分析' },
      { type: 'attractions', name: '景点报表', icon: '🗺️', desc: '景点数据分析' },
      { type: 'revenue', name: '营收报表', icon: '💰', desc: '营收数据统计' }
    ];

    const orderData = ref([
      { date: '2026-03-20', totalOrders: 156, pendingOrders: 12, paidOrders: 98, completedOrders: 42, refundOrders: 4, totalAmount: 25800, refundAmount: 480, netAmount: 25320 },
      { date: '2026-03-21', totalOrders: 182, pendingOrders: 15, paidOrders: 112, completedOrders: 50, refundOrders: 5, totalAmount: 31200, refundAmount: 600, netAmount: 30600 },
      { date: '2026-03-22', totalOrders: 168, pendingOrders: 10, paidOrders: 105, completedOrders: 48, refundOrders: 5, totalAmount: 28500, refundAmount: 520, netAmount: 27980 },
      { date: '2026-03-23', totalOrders: 195, pendingOrders: 18, paidOrders: 120, completedOrders: 52, refundOrders: 5, totalAmount: 35600, refundAmount: 680, netAmount: 34920 },
      { date: '2026-03-24', totalOrders: 210, pendingOrders: 20, paidOrders: 130, completedOrders: 55, refundOrders: 5, totalAmount: 38520, refundAmount: 720, netAmount: 37800 }
    ]);

    const userData = ref([
      { date: '2026-03-20', totalUsers: 12500, newUsers: 35, activeUsers: 856, orderUsers: 120, retentionRate: 85.2 },
      { date: '2026-03-21', totalUsers: 12520, newUsers: 42, activeUsers: 920, orderUsers: 135, retentionRate: 86.5 },
      { date: '2026-03-22', totalUsers: 12545, newUsers: 38, activeUsers: 880, orderUsers: 128, retentionRate: 84.8 },
      { date: '2026-03-23', totalUsers: 12568, newUsers: 45, activeUsers: 950, orderUsers: 142, retentionRate: 87.2 },
      { date: '2026-03-24', totalUsers: 12580, newUsers: 48, activeUsers: 980, orderUsers: 150, retentionRate: 88.5 }
    ]);

    const attractionData = ref([
      { name: '故宫博物院', visits: 15800, orders: 1256, tickets: 2580, revenue: 154800, rating: 4.8 },
      { name: '八达岭长城', visits: 12600, orders: 980, tickets: 1860, revenue: 74400, rating: 4.7 },
      { name: '颐和园', visits: 10200, orders: 756, tickets: 1520, revenue: 45600, rating: 4.6 },
      { name: '天坛公园', visits: 8500, orders: 520, tickets: 1050, revenue: 15750, rating: 4.5 },
      { name: '圆明园', visits: 7200, orders: 410, tickets: 820, revenue: 8200, rating: 4.4 }
    ]);

    const revenueStats = reactive({
      total: 258000,
      attraction: 120000,
      hotel: 98000,
      restaurant: 40000
    });

    const getReportName = () => {
      const report = reportTypes.find(r => r.type === activeReport.value);
      return report ? report.name.replace('报表', '') : '';
    };

    const handleQuery = () => {
      ElMessage.success('查询成功');
    };

    const handleExport = () => {
      ElMessage.success('Excel导出成功');
    };

    const handlePrint = () => {
      ElMessage.info('正在准备打印...');
    };

    const initRevenueChart = () => {
      if (activeReport.value !== 'revenue' || !revenueChartRef.value) return;

      const echarts = require('echarts');
      revenueChart = echarts.init(revenueChartRef.value);
      revenueChart.setOption({
        tooltip: { trigger: 'axis' },
        legend: { data: ['门票收入', '酒店收入', '餐饮收入', '总收入'] },
        grid: { left: '3%', right: '4%', bottom: '3%', containLabel: true },
        xAxis: {
          type: 'category',
          data: ['1月', '2月', '3月', '4月', '5月', '6月']
        },
        yAxis: { type: 'value' },
        series: [
          { name: '门票收入', type: 'bar', data: [25000, 28000, 32000, 35000, 38000, 40000] },
          { name: '酒店收入', type: 'bar', data: [18000, 20000, 22000, 25000, 28000, 30000] },
          { name: '餐饮收入', type: 'bar', data: [8000, 9000, 10000, 12000, 14000, 15000] },
          { name: '总收入', type: 'line', data: [51000, 57000, 64000, 72000, 80000, 85000], smooth: true }
        ]
      });
    };

    watch(activeReport, () => {
      setTimeout(initRevenueChart, 100);
    });

    onMounted(() => {
      setTimeout(initRevenueChart, 100);
    });

    onUnmounted(() => {
      revenueChart?.dispose();
    });

    return {
      activeReport,
      reportTypes,
      dateRange,
      orderData,
      userData,
      attractionData,
      revenueStats,
      revenueChartRef,
      getReportName,
      handleQuery,
      handleExport,
      handlePrint
    };
  }
};
</script>

<style scoped>
.report-type-card {
  padding: 24px;
  background: #f5f7fa;
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.3s;
  border: 2px solid transparent;
}

.report-type-card:hover,
.report-type-card.active {
  background: #fff;
  border-color: #409EFF;
  box-shadow: 0 2px 12px rgba(64, 158, 255, 0.2);
}

.report-icon {
  font-size: 36px;
  margin-bottom: 12px;
}

.report-name {
  font-size: 18px;
  font-weight: bold;
  color: #333;
  margin-bottom: 8px;
}

.report-desc {
  font-size: 14px;
  color: #999;
}

.filter-bar {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.filter-actions {
  display: flex;
  gap: 10px;
}
</style>
