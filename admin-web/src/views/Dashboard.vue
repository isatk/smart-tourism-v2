<template>
  <div class="dashboard-page">
    <!-- 统计卡片 -->
    <div class="stats-grid">
      <div class="stat-card" v-for="(item, index) in statsData" :key="index">
        <div class="stat-icon" :style="{ background: item.color }">
          <el-icon :size="24">
            <component :is="item.icon" />
          </el-icon>
        </div>
        <div class="stat-info">
          <h3>{{ item.value }}</h3>
          <p>{{ item.title }}</p>
          <span class="stat-growth" :class="item.growth >= 0 ? 'positive' : 'negative'">
            {{ item.growth >= 0 ? '↑' : '↓' }}{{ Math.abs(item.growth) }}% 较上周
          </span>
        </div>
      </div>
    </div>

    <!-- 图表区域 -->
    <el-row :gutter="20" style="margin-bottom: 20px;">
      <el-col :span="16">
        <div class="admin-card">
          <div class="card-header">
            <h3>订单趋势（近7天）</h3>
            <el-radio-group v-model="orderTimeRange" size="small">
              <el-radio-button label="week">本周</el-radio-button>
              <el-radio-button label="month">本月</el-radio-button>
              <el-radio-button label="year">本年</el-radio-button>
            </el-radio-group>
          </div>
          <div ref="orderChartRef" style="width: 100%; height: 320px; padding: 16px;"></div>
        </div>
      </el-col>
      <el-col :span="8">
        <div class="admin-card">
          <div class="card-header">
            <h3>订单类型分布</h3>
          </div>
          <div ref="pieChartRef" style="width: 100%; height: 320px; padding: 16px;"></div>
        </div>
      </el-col>
    </el-row>

    <el-row :gutter="20" style="margin-bottom: 20px;">
      <el-col :span="12">
        <div class="admin-card">
          <div class="card-header">
            <h3>营收统计（近30天）</h3>
          </div>
          <div ref="revenueChartRef" style="width: 100%; height: 280px; padding: 16px;"></div>
        </div>
      </el-col>
      <el-col :span="12">
        <div class="admin-card">
          <div class="card-header">
            <h3>用户增长趋势</h3>
          </div>
          <div ref="userChartRef" style="width: 100%; height: 280px; padding: 16px;"></div>
        </div>
      </el-col>
    </el-row>

    <!-- 底部两栏 -->
    <el-row :gutter="20">
      <el-col :span="12">
        <div class="admin-card">
          <div class="card-header">
            <h3>最新订单</h3>
            <el-button type="primary" link @click="$router.push('/orders')">查看更多</el-button>
          </div>
          <el-table :data="latestOrders" style="width: 100%" size="small">
            <el-table-column prop="orderNo" label="订单号" width="160" />
            <el-table-column prop="userName" label="用户" width="100" />
            <el-table-column prop="itemName" label="订单内容" min-width="150" />
            <el-table-column prop="amount" label="金额" width="100">
              <template #default="{ row }">
                <span style="color: var(--primary-color); font-weight: 600;">¥{{ row.amount }}</span>
              </template>
            </el-table-column>
            <el-table-column prop="status" label="状态" width="90">
              <template #default="{ row }">
                <span class="status-badge" :class="getStatusClass(row.status)">
                  {{ row.statusText }}
                </span>
              </template>
            </el-table-column>
          </el-table>
        </div>
      </el-col>
      <el-col :span="12">
        <div class="admin-card">
          <div class="card-header">
            <h3>待办事项</h3>
            <el-badge :value="pendingTasks.length" :hidden="pendingTasks.length === 0">
              <el-button type="primary" link>处理</el-button>
            </el-badge>
          </div>
          <div class="task-list">
            <div v-for="(task, index) in pendingTasks" :key="index" class="task-item">
              <div class="task-icon" :style="{ background: task.color }">
                <el-icon :size="16" color="#fff">
                  <component :is="task.icon" />
                </el-icon>
              </div>
              <div class="task-content">
                <p class="task-title">{{ task.title }}</p>
                <p class="task-desc">{{ task.desc }}</p>
              </div>
              <el-button size="small" type="primary" link>处理</el-button>
            </div>
            <el-empty v-if="pendingTasks.length === 0" description="暂无待办事项" :image-size="60" />
          </div>
        </div>
      </el-col>
    </el-row>
  </div>
</template>

<script>
import { ref, reactive, onMounted, onUnmounted } from 'vue';

export default {
  name: 'Dashboard',
  setup() {
    const orderChartRef = ref(null);
    const pieChartRef = ref(null);
    const revenueChartRef = ref(null);
    const userChartRef = ref(null);

    let charts = {};

    const orderTimeRange = ref('week');

    const statsData = ref([
      { title: '总用户数', value: '-', growth: 0, color: 'linear-gradient(135deg, #006767, #008B8B)', icon: 'User' },
      { title: '今日订单', value: '-', growth: 0, color: 'linear-gradient(135deg, #10B981, #34D399)', icon: 'ShoppingCart' },
      { title: '今日营收', value: '-', growth: 0, color: 'linear-gradient(135deg, #F59E0B, #FBBF24)', icon: 'Money' },
      { title: '待处理', value: '-', growth: 0, color: 'linear-gradient(135deg, #EF4444, #F87171)', icon: 'Bell' }
    ]);

    const latestOrders = ref([]);
    const pendingTasks = ref([
      { title: '待处理退款申请', desc: '有3笔退款申请需要处理', icon: 'Wallet', color: '#EF4444' },
      { title: '待审核景点', desc: '有新景点信息等待审核', icon: 'Document', color: '#F59E0B' },
      { title: '待处理投诉', desc: '有2条用户投诉需要回复', icon: 'Warning', color: '#94A3B8' }
    ]);

    const getStatusClass = (status) => {
      const map = { pending: 'warning', paid: 'success', used: 'info', refund: 'danger' };
      return map[status] || 'info';
    };

    const getStatusText = (status) => {
      const map = { pending: '待支付', paid: '已支付', used: '已使用', refund: '已退款' };
      return map[status] || status;
    };

    const loadStats = async () => {
      try {
        const res = await fetch('http://localhost:3000/api/dashboard/stats', {
          headers: { Authorization: `Bearer ${localStorage.getItem('token')}` }
        }).then(r => r.json()).catch(() => null);

        if (res && res.code === 0) {
          const { users, orders, revenue, pending } = res.data;
          statsData.value = [
            { title: '总用户数', value: (users?.total || 0).toLocaleString(), growth: users?.growth || 0, color: 'linear-gradient(135deg, #006767, #008B8B)', icon: 'User' },
            { title: '今日订单', value: String(orders?.today || 0), growth: orders?.growth || 0, color: 'linear-gradient(135deg, #10B981, #34D399)', icon: 'ShoppingCart' },
            { title: '今日营收', value: '¥' + ((revenue?.today || 0).toLocaleString()), growth: revenue?.growth || 0, color: 'linear-gradient(135deg, #F59E0B, #FBBF24)', icon: 'Money' },
            { title: '待处理', value: String(pending?.total || 0), growth: pending?.growth || 0, color: 'linear-gradient(135deg, #EF4444, #F87171)', icon: 'Bell' }
          ];
        }
      } catch (e) {
        console.error('加载统计数据失败', e);
      }
    };

    const initCharts = () => {
      const echarts = require('echarts');

      // 订单趋势图
      charts.order = echarts.init(orderChartRef.value);
      charts.order.setOption({
        tooltip: { trigger: 'axis' },
        legend: { data: ['订单数', '营收（元）'], top: 0 },
        grid: { left: '3%', right: '4%', bottom: '3%', containLabel: true },
        xAxis: { type: 'category', data: ['周一', '周二', '周三', '周四', '周五', '周六', '周日'], axisLine: { lineStyle: { color: '#E2E8F0' } } },
        yAxis: [
          { type: 'value', name: '订单数', axisLine: { show: false }, splitLine: { lineStyle: { color: '#F1F5F9' } } },
          { type: 'value', name: '营收', position: 'right', axisLine: { show: false }, splitLine: { show: false } }
        ],
        series: [
          { name: '订单数', type: 'bar', data: [0, 0, 0, 0, 0, 0, 0], itemStyle: { color: '#006767', borderRadius: [4, 4, 0, 0] } },
          { name: '营收（元）', type: 'line', yAxisIndex: 1, data: [0, 0, 0, 0, 0, 0, 0], smooth: true, itemStyle: { color: '#F59E0B' } }
        ]
      });

      // 饼图
      charts.pie = echarts.init(pieChartRef.value);
      charts.pie.setOption({
        tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
        legend: { bottom: '5%', left: 'center' },
        series: [{
          type: 'pie',
          radius: ['45%', '70%'],
          avoidLabelOverlap: false,
          itemStyle: { borderRadius: 10, borderColor: '#fff', borderWidth: 2 },
          label: { show: false, position: 'center' },
          emphasis: { label: { show: true, fontSize: 16, fontWeight: 'bold' } },
          labelLine: { show: false },
          data: [
            { value: 0, name: '景点门票', itemStyle: { color: '#006767' } },
            { value: 0, name: '酒店预订', itemStyle: { color: '#10B981' } },
            { value: 0, name: '餐饮消费', itemStyle: { color: '#F59E0B' } },
            { value: 0, name: '其他', itemStyle: { color: '#94A3B8' } }
          ]
        }]
      });

      // 营收趋势
      charts.revenue = echarts.init(revenueChartRef.value);
      charts.revenue.setOption({
        tooltip: { trigger: 'axis' },
        grid: { left: '3%', right: '4%', bottom: '3%', containLabel: true },
        xAxis: { type: 'category', boundaryGap: false, data: Array.from({ length: 30 }, (_, i) => `${i + 1}日`), axisLine: { lineStyle: { color: '#E2E8F0' } } },
        yAxis: { type: 'value', axisLine: { show: false }, splitLine: { lineStyle: { color: '#F1F5F9' } } },
        series: [{
          type: 'line', smooth: true,
          areaStyle: { color: { type: 'linear', x: 0, y: 0, x2: 0, y2: 1, colorStops: [{ offset: 0, color: 'rgba(245, 158, 11, 0.3)' }, { offset: 1, color: 'rgba(245, 158, 11, 0.05)' }] } },
          data: Array(30).fill(0),
          itemStyle: { color: '#F59E0B' },
          lineStyle: { color: '#F59E0B' }
        }]
      });

      // 用户增长
      charts.user = echarts.init(userChartRef.value);
      charts.user.setOption({
        tooltip: { trigger: 'axis' },
        grid: { left: '3%', right: '4%', bottom: '3%', containLabel: true },
        xAxis: { type: 'category', data: ['1月', '2月', '3月', '4月', '5月', '6月'], axisLine: { lineStyle: { color: '#E2E8F0' } } },
        yAxis: { type: 'value', min: 0, axisLine: { show: false }, splitLine: { lineStyle: { color: '#F1F5F9' } } },
        series: [{
          type: 'bar', barWidth: '50%',
          data: [0, 0, 0, 0, 0, 0],
          itemStyle: {
            color: { type: 'linear', x: 0, y: 0, x2: 0, y2: 1, colorStops: [{ offset: 0, color: '#006767' }, { offset: 1, color: '#008B8B' }] },
            borderRadius: [4, 4, 0, 0]
          }
        }]
      });
    };

    const handleResize = () => {
      Object.values(charts).forEach(chart => chart?.resize());
    };

    onMounted(async () => {
      await loadStats();
      setTimeout(() => { initCharts(); }, 100);
      window.addEventListener('resize', handleResize);
    });

    onUnmounted(() => {
      window.removeEventListener('resize', handleResize);
      Object.values(charts).forEach(chart => chart?.dispose());
    });

    return {
      statsData, latestOrders, pendingTasks, orderTimeRange,
      orderChartRef, pieChartRef, revenueChartRef, userChartRef,
      getStatusClass, getStatusText
    };
  }
};
</script>

<style scoped>
.dashboard-page {
  min-height: 100%;
}

/* 统计卡片 */
.stat-card {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 20px;
}

.stat-icon {
  width: 56px;
  height: 56px;
  border-radius: var(--radius-md);
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.stat-info h3 {
  font-size: 26px;
  font-weight: 700;
  color: var(--text-primary);
  line-height: 1.2;
}

.stat-info p {
  font-size: 13px;
  color: var(--text-secondary);
  margin-top: 2px;
}

.stat-growth {
  font-size: 12px;
  margin-top: 4px;
  display: inline-block;
}

.stat-growth.positive {
  color: var(--success-color);
}

.stat-growth.negative {
  color: var(--danger-color);
}

/* 卡片头部 */
.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 16px 20px;
  border-bottom: 1px solid var(--border-color);
}

.card-header h3 {
  font-size: 15px;
  font-weight: 600;
  color: var(--text-primary);
}

/* 待办列表 */
.task-list {
  padding: 8px 0;
}

.task-item {
  display: flex;
  align-items: center;
  padding: 14px 20px;
  border-bottom: 1px solid var(--border-light);
  transition: background var(--transition-fast);
}

.task-item:last-child {
  border-bottom: none;
}

.task-item:hover {
  background: var(--bg-hover);
}

.task-icon {
  width: 38px;
  height: 38px;
  border-radius: var(--radius-sm);
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 14px;
  flex-shrink: 0;
}

.task-content {
  flex: 1;
}

.task-title {
  font-size: 14px;
  font-weight: 500;
  color: var(--text-primary);
  margin-bottom: 3px;
}

.task-desc {
  font-size: 12px;
  color: var(--text-muted);
}
</style>
