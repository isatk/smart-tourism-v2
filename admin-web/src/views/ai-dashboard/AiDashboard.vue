<template>
  <div class="ai-dashboard">
    <!-- 顶部标题栏 -->
    <div class="dashboard-header">
      <div class="header-left">
        <div class="ai-badge">
          <span class="ai-dot"></span>
          AI 服务状态
        </div>
        <span class="status-text" :class="aiStatus === 'online' ? 'status-online' : 'status-offline'">
          {{ aiStatus === 'online' ? '在线' : '离线' }}
        </span>
      </div>
      <div class="header-right">
        <el-button size="small" @click="refreshData">
          <el-icon><Refresh /></el-icon> 刷新数据
        </el-button>
        <el-button size="small" type="primary" @click="onViewDetails">
          查看详情
        </el-button>
      </div>
    </div>

    <!-- 统计卡片 -->
    <el-row :gutter="16" class="stats-row">
      <el-col :span="6">
        <div class="stat-card ai-gradient-blue">
          <div class="stat-value">{{ statsData.todayChats }}</div>
          <div class="stat-label">今日对话数</div>
          <div class="stat-trend" :class="statsData.chatGrowth >= 0 ? 'trend-up' : 'trend-down'">
            {{ statsData.chatGrowth >= 0 ? '↑' : '↓' }}{{ Math.abs(statsData.chatGrowth) }}% 较昨日
          </div>
        </div>
      </el-col>
      <el-col :span="6">
        <div class="stat-card ai-gradient-green">
          <div class="stat-value">{{ statsData.activeUsers }}</div>
          <div class="stat-label">活跃用户</div>
          <div class="stat-trend trend-up">↑{{ statsData.userGrowth }}% 较昨日</div>
        </div>
      </el-col>
      <el-col :span="6">
        <div class="stat-card ai-gradient-orange">
          <div class="stat-value">{{ statsData.avgResponseTime }}ms</div>
          <div class="stat-label">平均响应时长</div>
          <div class="stat-trend" :class="statsData.latencyTrend < 0 ? 'trend-up' : 'trend-down'">
            {{ statsData.latencyTrend < 0 ? '↓' : '↑' }}{{ Math.abs(statsData.latencyTrend) }}% 较昨日
          </div>
        </div>
      </el-col>
      <el-col :span="6">
        <div class="stat-card ai-gradient-purple">
          <div class="stat-value">{{ statsData.recommendConversion }}%</div>
          <div class="stat-label">推荐转化率</div>
          <div class="stat-trend trend-up">↑{{ statsData.conversionGrowth }}% 较昨日</div>
        </div>
      </el-col>
    </el-row>

    <!-- 图表区域 -->
    <el-row :gutter="16" class="charts-row">
      <!-- AI响应时效图表 -->
      <el-col :span="16">
        <div class="admin-card chart-card">
          <div class="card-header">
            <h3>🤖 AI响应时效分布</h3>
            <div class="header-actions">
              <el-radio-group v-model="responseTimeRange" size="small">
                <el-radio-button label="today">今日</el-radio-button>
                <el-radio-button label="week">本周</el-radio-button>
                <el-radio-button label="month">本月</el-radio-button>
              </el-radio-group>
            </div>
          </div>
          <div ref="responseTimeChartRef" style="width: 100%; height: 280px;"></div>
        </div>
      </el-col>
      <!-- AI服务状态环形图 -->
      <el-col :span="8">
        <div class="admin-card chart-card">
          <div class="card-header">
            <h3>📊 AI服务调用分布</h3>
          </div>
          <div ref="servicePieChartRef" style="width: 100%; height: 280px;"></div>
        </div>
      </el-col>
    </el-row>

    <!-- 第二行图表 -->
    <el-row :gutter="16" class="charts-row">
      <!-- 用户交互热力图 -->
      <el-col :span="12">
        <div class="admin-card chart-card">
          <div class="card-header">
            <h3>🔥 用户交互热力图</h3>
            <span class="card-subtitle">各时段用户活跃度分布</span>
          </div>
          <div ref="heatmapChartRef" style="width: 100%; height: 260px;"></div>
        </div>
      </el-col>
      <!-- 推荐转化漏斗 -->
      <el-col :span="12">
        <div class="admin-card chart-card">
          <div class="card-header">
            <h3>🎯 推荐转化漏斗</h3>
            <span class="card-subtitle">曝光 → 点击 → 转化</span>
          </div>
          <div ref="funnelChartRef" style="width: 100%; height: 260px;"></div>
        </div>
      </el-col>
    </el-row>

    <!-- 推荐转化率趋势 -->
    <el-row :gutter="16" class="charts-row">
      <el-col :span="24">
        <div class="admin-card chart-card">
          <div class="card-header">
            <h3>📈 推荐转化率趋势（近30天）</h3>
            <div class="header-actions">
              <el-radio-group v-model="conversionRange" size="small">
                <el-radio-button label="7d">近7天</el-radio-button>
                <el-radio-button label="30d">近30天</el-radio-button>
                <el-radio-button label="90d">近90天</el-radio-button>
              </el-radio-group>
            </div>
          </div>
          <div ref="conversionChartRef" style="width: 100%; height: 260px;"></div>
        </div>
      </el-col>
    </el-row>

    <!-- 热门推荐TOP10 -->
    <el-row :gutter="16">
      <el-col :span="24">
        <div class="admin-card">
          <div class="card-header">
            <h3>🏆 AI推荐热门TOP10</h3>
            <el-button type="primary" link @click="onViewAllRecommend">查看全部</el-button>
          </div>
          <el-table :data="topRecommendList" style="width: 100%" size="small">
            <el-table-column type="index" label="排名" width="60" align="center" />
            <el-table-column prop="name" label="推荐项名称" min-width="180" />
            <el-table-column prop="type" label="类型" width="100">
              <template #default="{ row }">
                <span class="type-tag" :class="'type-' + row.type">{{ row.typeText }}</span>
              </template>
            </el-table-column>
            <el-table-column prop="exposureCount" label="曝光次数" width="110" align="right" />
            <el-table-column prop="clickCount" label="点击次数" width="110" align="right" />
            <el-table-column prop="orderCount" label="转化订单" width="110" align="right" />
            <el-table-column prop="conversionRate" label="转化率" width="100" align="right">
              <template #default="{ row }">
                <span class="conversion-rate">{{ row.conversionRate }}%</span>
              </template>
            </el-table-column>
            <el-table-column prop="revenue" label="带来营收" width="120" align="right">
              <template #default="{ row }">
                <span class="revenue-value">¥{{ row.revenue.toLocaleString() }}</span>
              </template>
            </el-table-column>
          </el-table>
        </div>
      </el-col>
    </el-row>
  </div>
</template>

<script>
import { ref, reactive, onMounted, onUnmounted, watch } from 'vue'
import { Refresh } from '@element-plus/icons-vue'

export default {
  name: 'AiDashboard',
  components: { Refresh },
  setup() {
    const responseTimeChartRef = ref(null)
    const servicePieChartRef = ref(null)
    const heatmapChartRef = ref(null)
    const funnelChartRef = ref(null)
    const conversionChartRef = ref(null)

    let charts = {}

    const aiStatus = ref('online') // online | offline
    const responseTimeRange = ref('today')
    const conversionRange = ref('30d')

    const statsData = reactive({
      todayChats: 0,
      chatGrowth: 0,
      activeUsers: 0,
      userGrowth: 0,
      avgResponseTime: 0,
      latencyTrend: 0,
      recommendConversion: 0,
      conversionGrowth: 0
    })

    const topRecommendList = ref([])

    // 加载统计数据（后续对接真实API）
    const loadStats = async () => {
      // TODO: 对接真实API
      // const res = await fetch('/api/ai/stats').then(r => r.json())

      // 模拟数据
      statsData.todayChats = 1248
      statsData.chatGrowth = 18.5
      statsData.activeUsers = 386
      statsData.userGrowth = 12.3
      statsData.avgResponseTime = 320
      statsData.latencyTrend = -8.2
      statsData.recommendConversion = 23.6
      statsData.conversionGrowth = 5.4
    }

    // 加载热门推荐列表
    const loadTopRecommend = async () => {
      // TODO: 对接真实API
      // const res = await fetch('/api/ai/top-recommend').then(r => r.json())

      // 模拟数据
      topRecommendList.value = [
        { name: '石林风景区门票', type: 'attraction', typeText: '景点', exposureCount: 12580, clickCount: 3210, orderCount: 486, conversionRate: 15.1, revenue: 58320 },
        { name: '昆明花之城豪生国际大酒店', type: 'hotel', typeText: '酒店', exposureCount: 9860, clickCount: 1890, orderCount: 312, conversionRate: 16.5, revenue: 187200 },
        { name: '云南过桥米线旗舰店', type: 'restaurant', typeText: '餐饮', exposureCount: 8650, clickCount: 2100, orderCount: 428, conversionRate: 20.4, revenue: 25680 },
        { name: '大理古城深度游', type: 'attraction', typeText: '景点', exposureCount: 7200, clickCount: 1580, orderCount: 265, conversionRate: 16.8, revenue: 39750 },
        { name: '丽江千古情演出票', type: 'attraction', typeText: '景点', exposureCount: 6800, clickCount: 1420, orderCount: 238, conversionRate: 16.8, revenue: 47600 },
        { name: '滇池海埂公园', type: 'attraction', typeText: '景点', exposureCount: 5400, clickCount: 980, orderCount: 142, conversionRate: 14.5, revenue: 5680 },
        { name: '玉龙雪山索道票', type: 'attraction', typeText: '景点', exposureCount: 5100, clickCount: 1120, orderCount: 198, conversionRate: 17.7, revenue: 79200 },
        { name: '昆明翠湖公园旁酒店', type: 'hotel', typeText: '酒店', exposureCount: 4200, clickCount: 780, orderCount: 156, conversionRate: 20.0, revenue: 46800 },
        { name: '野生菌火锅套餐', type: 'restaurant', typeText: '餐饮', exposureCount: 3800, clickCount: 860, orderCount: 196, conversionRate: 22.8, revenue: 19600 },
        { name: '西双版纳热带雨林', type: 'attraction', typeText: '景点', exposureCount: 3200, clickCount: 620, orderCount: 89, conversionRate: 14.4, revenue: 22250 }
      ]
    }

    // 初始化图表
    const initCharts = () => {
      const echarts = require('echarts')

      // AI响应时效分布图
      charts.responseTime = echarts.init(responseTimeChartRef.value)
      charts.responseTime.setOption({
        tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
        legend: { data: ['对话数', '平均响应时长'], top: 0 },
        grid: { left: '3%', right: '4%', bottom: '3%', containLabel: true },
        xAxis: {
          type: 'category',
          data: ['0-100ms', '100-300ms', '300-500ms', '500-1000ms', '1-2s', '>2s'],
          axisLine: { lineStyle: { color: '#E2E8F0' } }
        },
        yAxis: [
          { type: 'value', name: '对话数', axisLine: { show: false }, splitLine: { lineStyle: { color: '#F1F5F9' } } },
          { type: 'value', name: '响应ms', axisLine: { show: false }, splitLine: { show: false } }
        ],
        series: [
          { name: '对话数', type: 'bar', data: [120, 480, 380, 180, 60, 28], itemStyle: { color: '#6366F1', borderRadius: [4, 4, 0, 0] } },
          { name: '平均响应时长', type: 'line', yAxisIndex: 1, data: [80, 220, 380, 680, 1400, 2500], smooth: true, itemStyle: { color: '#10B981' } }
        ]
      })

      // AI服务调用分布饼图
      charts.servicePie = echarts.init(servicePieChartRef.value)
      charts.servicePie.setOption({
        tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
        legend: { bottom: '5%', left: 'center' },
        series: [{
          type: 'pie',
          radius: ['45%', '70%'],
          avoidLabelOverlap: false,
          itemStyle: { borderRadius: 8, borderColor: '#fff', borderWidth: 2 },
          label: { show: false, position: 'center' },
          emphasis: { label: { show: true, fontSize: 14, fontWeight: 'bold' } },
          labelLine: { show: false },
          data: [
            { value: 580, name: '景点推荐', itemStyle: { color: '#6366F1' } },
            { value: 320, name: '酒店推荐', itemStyle: { color: '#10B981' } },
            { value: 210, name: '餐饮推荐', itemStyle: { color: '#F59E0B' } },
            { value: 98, name: '路线规划', itemStyle: { color: '#EF4444' } },
            { value: 40, name: '其他咨询', itemStyle: { color: '#94A3B8' } }
          ]
        }]
      })

      // 用户交互热力图（模拟24小时分布）
      const hours = Array.from({ length: 24 }, (_, i) => `${i}:00`)
      const heatmapData = []
      for (let i = 0; i < 24; i++) {
        // 模拟高峰时段数据
        let value = 20 + Math.random() * 30
        if (i >= 9 && i <= 11) value = 60 + Math.random() * 40
        if (i >= 14 && i <= 17) value = 50 + Math.random() * 50
        if (i >= 19 && i <= 22) value = 70 + Math.random() * 30
        if (i >= 0 && i <= 6) value = 5 + Math.random() * 15
        heatmapData.push([i, 0, Math.round(value)])
      }

      charts.heatmap = echarts.init(heatmapChartRef.value)
      charts.heatmap.setOption({
        tooltip: { formatter: (p) => `${p.data[0]}:00 - ${p.data[0] + 1}:00<br/>活跃用户: ${p.data[2]}` },
        visualMap: { min: 0, max: 100, calculable: false, orient: 'horizontal', left: 'center', bottom: 0, inRange: { color: ['#E0E7FF', '#6366F1'] } },
        grid: { left: '3%', right: '3%', top: '5%', bottom: '25%', containLabel: true },
        xAxis: { type: 'category', data: hours, axisLine: { lineStyle: { color: '#E2E8F0' } }, axisLabel: { interval: 3, fontSize: 10 } },
        yAxis: { type: 'category', data: [''], axisLine: { show: false }, axisTick: { show: false } },
        series: [{ type: 'heatmap', data: heatmapData, itemStyle: { borderRadius: 4, borderColor: '#fff', borderWidth: 2 } }]
      })

      // 推荐转化漏斗
      charts.funnel = echarts.init(funnelChartRef.value)
      charts.funnel.setOption({
        tooltip: { trigger: 'item', formatter: '{b}: {c}' },
        legend: { bottom: 0, left: 'center' },
        series: [{
          type: 'funnel',
          left: '10%',
          top: 20,
          bottom: 40,
          width: '80%',
          min: 0,
          max: 100,
          minSize: '0%',
          maxSize: '100%',
          sort: 'descending',
          gap: 4,
          label: { show: true, position: 'inside', formatter: '{b}\n{c}次' },
          labelLine: { show: false },
          itemStyle: { borderColor: '#fff', borderWidth: 2, borderRadius: 4 },
          data: [
            { value: 100, name: '曝光', itemStyle: { color: '#6366F1' } },
            { value: 60, name: '点击', itemStyle: { color: '#8B5CF6' } },
            { value: 35, name: '咨询', itemStyle: { color: '#A78BFA' } },
            { value: 18, name: '下单', itemStyle: { color: '#10B981' } },
            { value: 12, name: '支付', itemStyle: { color: '#34D399' } }
          ]
        }]
      })

      // 推荐转化率趋势图
      charts.conversion = echarts.init(conversionChartRef.value)
      const days30 = Array.from({ length: 30 }, (_, i) => `${i + 1}日`)
      const conversionData = Array.from({ length: 30 }, (_, i) => {
        let base = 18 + Math.sin(i / 5) * 5
        return parseFloat((base + Math.random() * 4).toFixed(1))
      })
      charts.conversion.setOption({
        tooltip: { trigger: 'axis' },
        legend: { data: ['推荐转化率', '目标值'], top: 0 },
        grid: { left: '3%', right: '4%', bottom: '3%', containLabel: true },
        xAxis: { type: 'category', data: days30, axisLine: { lineStyle: { color: '#E2E8F0' } }, axisLabel: { interval: 4 } },
        yAxis: { type: 'value', min: 10, max: 30, axisLine: { show: false }, splitLine: { lineStyle: { color: '#F1F5F9' } } },
        series: [
          {
            name: '推荐转化率',
            type: 'line',
            smooth: true,
            data: conversionData,
            areaStyle: {
              color: {
                type: 'linear', x: 0, y: 0, x2: 0, y2: 1,
                colorStops: [{ offset: 0, color: 'rgba(99, 102, 241, 0.3)' }, { offset: 1, color: 'rgba(99, 102, 241, 0.05)' }]
              }
            },
            itemStyle: { color: '#6366F1' }
          },
          {
            name: '目标值',
            type: 'line',
            symbol: 'none',
            lineStyle: { type: 'dashed', color: '#10B981' },
            data: Array(30).fill(20)
          }
        ]
      })
    }

    // 刷新数据
    const refreshData = async () => {
      await Promise.all([loadStats(), loadTopRecommend()])
      // 刷新图表数据
      if (charts.responseTime) charts.responseTime.resize()
      if (charts.servicePie) charts.servicePie.resize()
      if (charts.heatmap) charts.heatmap.resize()
      if (charts.funnel) charts.funnel.resize()
      if (charts.conversion) charts.conversion.resize()
    }

    // 查看详情
    const onViewDetails = () => {
      // TODO: 跳转到AI分析详情页
    }

    // 查看全部推荐
    const onViewAllRecommend = () => {
      // TODO: 跳转到推荐列表页
    }

    // 窗口大小变化时重绘图表
    const handleResize = () => {
      Object.values(charts).forEach(chart => chart?.resize())
    }

    onMounted(async () => {
      await Promise.all([loadStats(), loadTopRecommend()])
      setTimeout(() => { initCharts() }, 100)
      window.addEventListener('resize', handleResize)
    })

    onUnmounted(() => {
      window.removeEventListener('resize', handleResize)
      Object.values(charts).forEach(chart => chart?.dispose())
    })

    return {
      aiStatus,
      statsData,
      responseTimeRange,
      conversionRange,
      topRecommendList,
      refreshData,
      onViewDetails,
      onViewAllRecommend,
      responseTimeChartRef,
      servicePieChartRef,
      heatmapChartRef,
      funnelChartRef,
      conversionChartRef
    }
  }
}
</script>

<style scoped>
.ai-dashboard {
  min-height: 100%;
}

/* 顶部标题栏 */
.dashboard-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  padding: 16px 20px;
  background: linear-gradient(135deg, #6366F1, #8B5CF6);
  border-radius: 12px;
  color: #fff;
}

.header-left {
  display: flex;
  align-items: center;
  gap: 12px;
}

.ai-badge {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 16px;
  font-weight: 600;
}

.ai-dot {
  width: 10px;
  height: 10px;
  border-radius: 50%;
  background: #34D399;
  animation: pulse 2s infinite;
}

@keyframes pulse {
  0%, 100% { opacity: 1; transform: scale(1); }
  50% { opacity: 0.6; transform: scale(1.2); }
}

.status-text {
  font-size: 14px;
  padding: 4px 12px;
  border-radius: 20px;
}

.status-online {
  background: rgba(52, 211, 153, 0.2);
  color: #34D399;
}

.status-offline {
  background: rgba(239, 68, 68, 0.2);
  color: #EF4444;
}

.header-right {
  display: flex;
  gap: 8px;
}

/* 统计卡片 */
.stats-row {
  margin-bottom: 16px;
}

.stat-card {
  padding: 20px;
  border-radius: 12px;
  color: #fff;
}

.ai-gradient-blue {
  background: linear-gradient(135deg, #6366F1, #818CF8);
}

.ai-gradient-green {
  background: linear-gradient(135deg, #10B981, #34D399);
}

.ai-gradient-orange {
  background: linear-gradient(135deg, #F59E0B, #FBBF24);
}

.ai-gradient-purple {
  background: linear-gradient(135deg, #8B5CF6, #A78BFA);
}

.stat-value {
  font-size: 32px;
  font-weight: 700;
  margin-bottom: 4px;
}

.stat-label {
  font-size: 13px;
  opacity: 0.85;
  margin-bottom: 8px;
}

.stat-trend {
  font-size: 12px;
  opacity: 0.8;
}

.trend-up {
  color: #D1FAE5;
}

.trend-down {
  color: #FEE2E2;
}

/* 图表区域 */
.charts-row {
  margin-bottom: 16px;
}

.chart-card {
  height: 100%;
}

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

.card-subtitle {
  font-size: 12px;
  color: var(--text-muted);
  margin-left: 8px;
}

.header-actions {
  display: flex;
  align-items: center;
  gap: 8px;
}

/* 表格样式 */
.type-tag {
  display: inline-block;
  padding: 2px 8px;
  border-radius: 4px;
  font-size: 12px;
}

.type-attraction {
  background: #EEF2FF;
  color: #6366F1;
}

.type-hotel {
  background: #ECFDF5;
  color: #10B981;
}

.type-restaurant {
  background: #FFF7ED;
  color: #F59E0B;
}

.conversion-rate {
  color: #6366F1;
  font-weight: 600;
}

.revenue-value {
  color: #10B981;
  font-weight: 600;
}
</style>
